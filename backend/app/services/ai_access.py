"""Who may use the AI features, and how often (v2 smart assistant).

A user needs a profile, a one-time consent (user_profiles.ai_consent_at) and age >= 18. Each
feature has a daily quota per user, counted in ai_usage on the user's local date, so it resets
at local midnight. Gemini's free-tier limits are per Google Cloud project, so a project-wide cap
is counted in ai_usage_global on the America/Los_Angeles date (Gemini's daily reset). Both slots
are taken before the Gemini call and released if Gemini fails.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import UTC, date, datetime
from enum import StrEnum
from typing import Final

from sqlalchemy import select, update
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.orm import InstrumentedAttribute, Session

from app.core.config import Settings
from app.db.models import AiUsage, AiUsageGlobal, UserProfile
from app.services.adherence import end_of_local_day
from app.services.common import require_aware, zone
from app.services.screening import ADULT_AGE_YEARS, ProfileNotFoundError, age_in_years

GEMINI_QUOTA_ZONE: Final = "America/Los_Angeles"


class AiFeature(StrEnum):
    CHAT = "CHAT"
    VISION = "VISION"


class AiAccessError(Exception):
    pass


class AiConsentRequiredError(AiAccessError):
    """The user has not accepted the AI terms (POST /ai/consent)."""


class AiAgeRestrictedError(AiAccessError):
    """AI features are for adults only (age from user_profiles.birth_date)."""


class DailyQuotaExceededError(AiAccessError):
    def __init__(self, feature: AiFeature, resets_at: datetime) -> None:
        super().__init__(f"daily {feature.value} quota used; resets at {resets_at.isoformat()}")
        self.feature = feature
        self.resets_at = resets_at


class ProjectQuotaExceededError(AiAccessError):
    """The project-wide daily cap for this feature is used up (Gemini quota protection)."""

    def __init__(self, feature: AiFeature) -> None:
        super().__init__(f"project-wide daily {feature.value} cap reached")
        self.feature = feature


@dataclass(frozen=True)
class AiStatus:
    enabled: bool
    consent_at: datetime | None
    age_ok: bool
    chat_limit: int
    chat_remaining: int
    vision_limit: int
    vision_remaining: int
    resets_at: datetime


@dataclass(frozen=True)
class QuotaGrant:
    feature: AiFeature
    day: date
    remaining: int
    resets_at: datetime
    global_day: date


def ai_enabled(settings: Settings) -> bool:
    key = settings.GROQ_API_KEY if settings.AI_PROVIDER == "groq" else settings.GEMINI_API_KEY
    return settings.AI_ENABLED and key is not None and bool(key.get_secret_value().strip())


def _limit(settings: Settings, feature: AiFeature) -> int:
    if feature is AiFeature.CHAT:
        return settings.AI_CHAT_DAILY_LIMIT
    return settings.AI_VISION_DAILY_LIMIT


def _global_limit(settings: Settings, feature: AiFeature) -> int:
    if feature is AiFeature.CHAT:
        return settings.AI_GLOBAL_CHAT_DAILY_LIMIT
    return settings.AI_GLOBAL_VISION_DAILY_LIMIT


def _user_column(feature: AiFeature) -> InstrumentedAttribute[int]:
    return AiUsage.chat_count if feature is AiFeature.CHAT else AiUsage.vision_count


def _global_column(feature: AiFeature) -> InstrumentedAttribute[int]:
    return AiUsageGlobal.chat_count if feature is AiFeature.CHAT else AiUsageGlobal.vision_count


def _profile(session: Session, user_id: int) -> UserProfile:
    profile = session.get(UserProfile, user_id)
    if profile is None:
        raise ProfileNotFoundError(f"user {user_id} has no user_profiles row")
    return profile


def _local_day(profile: UserProfile, now: datetime) -> date:
    require_aware(now, "now")
    return now.astimezone(zone(profile.timezone)).date()


def _used(session: Session, user_id: int, day: date) -> tuple[int, int]:
    row = session.execute(
        select(AiUsage.chat_count, AiUsage.vision_count).where(
            AiUsage.user_id == user_id, AiUsage.day == day
        )
    ).one_or_none()
    return (0, 0) if row is None else (row.chat_count, row.vision_count)


def ai_status(session: Session, user_id: int, now: datetime, settings: Settings) -> AiStatus:
    profile = _profile(session, user_id)
    day = _local_day(profile, now)
    chat_used, vision_used = _used(session, user_id, day)
    chat_limit = _limit(settings, AiFeature.CHAT)
    vision_limit = _limit(settings, AiFeature.VISION)
    return AiStatus(
        enabled=ai_enabled(settings),
        consent_at=(
            profile.ai_consent_at.astimezone(UTC)
            if profile.ai_consent_at is not None
            and (profile.ai_consent_provider or "gemini") == settings.AI_PROVIDER
            else None
        ),
        age_ok=age_in_years(profile.birth_date, day) >= ADULT_AGE_YEARS,
        chat_limit=chat_limit,
        chat_remaining=max(chat_limit - chat_used, 0),
        vision_limit=vision_limit,
        vision_remaining=max(vision_limit - vision_used, 0),
        resets_at=end_of_local_day(day, profile.timezone),
    )


def give_consent(
    session: Session, user_id: int, now: datetime, provider: str = "gemini"
) -> datetime:
    """Record consent for a provider; require a new decision after a switch."""
    require_aware(now, "now")
    profile = _profile(session, user_id)
    if profile.ai_consent_at is None or (profile.ai_consent_provider or "gemini") != provider:
        profile.ai_consent_at = now
        profile.ai_consent_provider = provider
        session.flush()
    assert profile.ai_consent_at is not None
    return profile.ai_consent_at.astimezone(UTC)


def withdraw_consent(session: Session, user_id: int) -> None:
    profile = _profile(session, user_id)
    profile.ai_consent_at = None
    profile.ai_consent_provider = None
    session.flush()


def require_adult(session: Session, user_id: int, now: datetime) -> UserProfile:
    profile = _profile(session, user_id)
    if age_in_years(profile.birth_date, _local_day(profile, now)) < ADULT_AGE_YEARS:
        raise AiAgeRestrictedError("AI features are for users aged 18 or over")
    return profile


def require_consent(
    session: Session, user_id: int, now: datetime, provider: str = "gemini"
) -> UserProfile:
    """Consent and age checks without touching the quota."""
    profile = _profile(session, user_id)
    if profile.ai_consent_at is None or (profile.ai_consent_provider or "gemini") != provider:
        raise AiConsentRequiredError(f"user {user_id} has not accepted the AI terms")
    return require_adult(session, user_id, now)


def consume(
    session: Session, user_id: int, feature: AiFeature, now: datetime, settings: Settings
) -> QuotaGrant:
    """Take one slot of today's quota, atomically. Raises DailyQuotaExceededError when full."""
    profile = require_consent(session, user_id, now, settings.AI_PROVIDER)
    day = _local_day(profile, now)
    resets_at = end_of_local_day(day, profile.timezone)
    limit = _limit(settings, feature)
    if limit <= 0:
        raise DailyQuotaExceededError(feature, resets_at)
    column = _user_column(feature)
    statement = insert(AiUsage).values(user_id=user_id, day=day, **{column.key: 1})
    count = session.execute(
        statement.on_conflict_do_update(
            index_elements=[AiUsage.user_id, AiUsage.day],
            set_={column.key: column + 1},
            where=column < limit,
        ).returning(column)
    ).scalar_one_or_none()
    if count is None:
        raise DailyQuotaExceededError(feature, resets_at)
    global_day = now.astimezone(zone(GEMINI_QUOTA_ZONE)).date()
    if not _take_global(session, feature, global_day, _global_limit(settings, feature)):
        _release_user(session, user_id, feature, day)
        raise ProjectQuotaExceededError(feature)
    return QuotaGrant(feature, day, limit - count, resets_at, global_day)


def _take_global(session: Session, feature: AiFeature, day: date, limit: int) -> bool:
    if limit <= 0:
        return False
    column = _global_column(feature)
    statement = insert(AiUsageGlobal).values(day=day, **{column.key: 1})
    count = session.execute(
        statement.on_conflict_do_update(
            index_elements=[AiUsageGlobal.day],
            set_={column.key: column + 1},
            where=column < limit,
        ).returning(column)
    ).scalar_one_or_none()
    return count is not None


def _release_user(session: Session, user_id: int, feature: AiFeature, day: date) -> None:
    column = _user_column(feature)
    session.execute(
        update(AiUsage)
        .where(AiUsage.user_id == user_id, AiUsage.day == day, column > 0)
        .values({column.key: column - 1})
    )


def release(session: Session, user_id: int, grant: QuotaGrant) -> None:
    """Give back both slots when the Gemini call failed (never below zero)."""
    _release_user(session, user_id, grant.feature, grant.day)
    column = _global_column(grant.feature)
    session.execute(
        update(AiUsageGlobal)
        .where(AiUsageGlobal.day == grant.global_day, column > 0)
        .values({column.key: column - 1})
    )
