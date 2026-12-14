"""AI access (v2): consent, age gate, daily quotas at local midnight, minimal Gemini context."""

from __future__ import annotations

import json
from datetime import UTC, date, datetime, timedelta

import pytest
from pydantic import SecretStr
from sqlalchemy import select
from sqlalchemy.engine import Connection
from sqlalchemy.orm import Session

from app.ai.privacy import ALLOWED_CONTEXT_KEYS, build_context
from app.core.config import Settings
from app.db.models import AiUsageGlobal, Allergen, User
from app.services.ai_access import (
    AiAgeRestrictedError,
    AiConsentRequiredError,
    AiFeature,
    DailyQuotaExceededError,
    ProjectQuotaExceededError,
    ai_enabled,
    ai_status,
    consume,
    give_consent,
    release,
    require_consent,
    withdraw_consent,
)
from tests.builders import make_consumption_log, make_user_allergen_pref, make_user_profile
from tests.services.conftest import NOW, add_conditions, case_2_user, plan_target

SETTINGS = Settings(AI_CHAT_DAILY_LIMIT=2, AI_VISION_DAILY_LIMIT=1)


def consenting_user(conn: Connection, session: Session, **profile: object) -> int:
    user = make_user_profile(conn, **profile)
    give_consent(session, user, NOW)
    return user


@pytest.mark.parametrize(
    ("enabled", "key", "expected"),
    [(True, "k", True), (False, "k", False), (True, "", False), (True, None, False)],
)
def test_ai_is_enabled_only_with_flag_and_key(
    enabled: bool, key: str | None, expected: bool
) -> None:
    settings = Settings(AI_ENABLED=enabled, GEMINI_API_KEY=None if key is None else SecretStr(key))
    assert ai_enabled(settings) is expected


def test_status_reports_quota_and_local_reset(session: Session, integrity_conn: Connection) -> None:
    user = make_user_profile(integrity_conn, timezone="Africa/Tripoli")
    status = ai_status(session, user, NOW, SETTINGS)
    assert status.consent_at is None
    assert status.age_ok is True
    assert (status.chat_limit, status.chat_remaining) == (2, 2)
    assert (status.vision_limit, status.vision_remaining) == (1, 1)
    assert status.resets_at == datetime(2026, 10, 6, 22, 0, tzinfo=UTC)  # local midnight


def test_consent_is_recorded_once_and_can_be_withdrawn(
    session: Session, integrity_conn: Connection
) -> None:
    user = make_user_profile(integrity_conn)
    assert give_consent(session, user, NOW) == NOW
    assert give_consent(session, user, NOW + timedelta(days=1)) == NOW
    withdraw_consent(session, user)
    with pytest.raises(AiConsentRequiredError):
        require_consent(session, user, NOW)


def test_without_consent_nothing_is_consumed(session: Session, integrity_conn: Connection) -> None:
    user = make_user_profile(integrity_conn)
    with pytest.raises(AiConsentRequiredError):
        consume(session, user, AiFeature.CHAT, NOW, SETTINGS)
    assert ai_status(session, user, NOW, SETTINGS).chat_remaining == 2


def test_minors_are_refused_until_their_18th_birthday(
    session: Session, integrity_conn: Connection
) -> None:
    user = consenting_user(integrity_conn, session, birth_date=date(2008, 10, 7))
    with pytest.raises(AiAgeRestrictedError):
        require_consent(session, user, NOW)
    assert ai_status(session, user, NOW, SETTINGS).age_ok is False
    birthday = NOW + timedelta(days=1)
    assert require_consent(session, user, birthday).user_id == user


def test_quota_counts_down_and_then_refuses(session: Session, integrity_conn: Connection) -> None:
    user = consenting_user(integrity_conn, session)
    assert consume(session, user, AiFeature.CHAT, NOW, SETTINGS).remaining == 1
    assert consume(session, user, AiFeature.CHAT, NOW, SETTINGS).remaining == 0
    with pytest.raises(DailyQuotaExceededError) as refused:
        consume(session, user, AiFeature.CHAT, NOW, SETTINGS)
    assert refused.value.resets_at == datetime(2026, 10, 7, tzinfo=UTC)
    assert consume(session, user, AiFeature.VISION, NOW, SETTINGS).remaining == 0
    status = ai_status(session, user, NOW, SETTINGS)
    assert (status.chat_remaining, status.vision_remaining) == (0, 0)


def test_quota_resets_at_local_midnight(session: Session, integrity_conn: Connection) -> None:
    user = consenting_user(integrity_conn, session, timezone="Africa/Tripoli")
    before_midnight = datetime(2026, 10, 6, 21, 59, tzinfo=UTC)  # 23:59 local
    after_midnight = datetime(2026, 10, 6, 22, 1, tzinfo=UTC)  # 00:01 local, next day
    consume(session, user, AiFeature.VISION, before_midnight, SETTINGS)
    with pytest.raises(DailyQuotaExceededError):
        consume(session, user, AiFeature.VISION, before_midnight, SETTINGS)
    grant = consume(session, user, AiFeature.VISION, after_midnight, SETTINGS)
    assert (grant.day, grant.remaining) == (date(2026, 10, 7), 0)


def test_a_failed_call_gives_its_slot_back(session: Session, integrity_conn: Connection) -> None:
    user = consenting_user(integrity_conn, session)
    grant = consume(session, user, AiFeature.CHAT, NOW, SETTINGS)
    release(session, user, grant)
    release(session, user, grant)  # never below zero
    assert ai_status(session, user, NOW, SETTINGS).chat_remaining == 2


GLOBAL_CAP = Settings(AI_CHAT_DAILY_LIMIT=5, AI_GLOBAL_CHAT_DAILY_LIMIT=2)


def global_chats(session: Session, day: date) -> int | None:
    return session.scalar(select(AiUsageGlobal.chat_count).where(AiUsageGlobal.day == day))


def test_project_cap_refuses_without_using_the_users_own_quota(
    session: Session, integrity_conn: Connection
) -> None:
    first = consenting_user(integrity_conn, session)
    second = consenting_user(integrity_conn, session)
    consume(session, first, AiFeature.CHAT, NOW, GLOBAL_CAP)
    grant = consume(session, second, AiFeature.CHAT, NOW, GLOBAL_CAP)
    assert grant.global_day == date(2026, 10, 6)  # 02:00 in Los Angeles
    with pytest.raises(ProjectQuotaExceededError):
        consume(session, second, AiFeature.CHAT, NOW, GLOBAL_CAP)
    assert ai_status(session, second, NOW, GLOBAL_CAP).chat_remaining == 4
    assert global_chats(session, grant.global_day) == 2


def test_release_gives_back_both_slots(session: Session, integrity_conn: Connection) -> None:
    user = consenting_user(integrity_conn, session)
    grant = consume(session, user, AiFeature.CHAT, NOW, GLOBAL_CAP)
    release(session, user, grant)
    assert ai_status(session, user, NOW, GLOBAL_CAP).chat_remaining == 5
    assert global_chats(session, grant.global_day) == 0


def test_project_cap_resets_at_pacific_midnight(
    session: Session, integrity_conn: Connection
) -> None:
    user = consenting_user(integrity_conn, session)
    one_slot = Settings(AI_CHAT_DAILY_LIMIT=5, AI_GLOBAL_CHAT_DAILY_LIMIT=1)
    before = datetime(2026, 10, 7, 6, 59, tzinfo=UTC)  # 23:59 PDT on 6 October
    after = datetime(2026, 10, 7, 7, 1, tzinfo=UTC)  # 00:01 PDT on 7 October
    consume(session, user, AiFeature.CHAT, before, one_slot)
    with pytest.raises(ProjectQuotaExceededError):
        consume(session, user, AiFeature.CHAT, before, one_slot)
    assert consume(session, user, AiFeature.CHAT, after, one_slot).global_day == date(2026, 10, 7)


def test_context_for_gemini_is_minimal_and_rounded(
    slice_session: Session, integrity_conn: Connection
) -> None:
    session = slice_session
    user = case_2_user(integrity_conn)  # 1200 kcal floor, Africa/Tripoli
    add_conditions(session, integrity_conn, user, "HYPERTENSION")
    plan_target(session, user)
    milk = session.execute(select(Allergen).where(Allergen.code == "MILK")).scalar_one_or_none()
    allergen = (
        milk or session.execute(select(Allergen).order_by(Allergen.allergen_id)).scalars().first()
    )
    assert allergen is not None
    make_user_allergen_pref(integrity_conn, user_id=user, allergen_id=allergen.allergen_id)
    snapshot = {"energy_kcal": "612", "carbohydrate": "77", "sodium": "840"}
    make_consumption_log(
        integrity_conn,
        user_id=user,
        consumed_at=NOW - timedelta(hours=1),
        log_date=date(2026, 10, 6),
        nutrients_snapshot={"computation_version": "calc_v1", "nutrients": snapshot},
    )

    context = build_context(session, user, NOW)
    payload = context.to_prompt()
    assert set(payload) == ALLOWED_CONTEXT_KEYS
    assert payload["conditions"] == ["HYPERTENSION"]
    assert payload["goal"] == "LOSE"
    assert payload["remaining_kcal"] == 600  # 1200 - 612 = 588, nearest 50
    assert payload["remaining_sodium_mg"] % 100 == 0
    assert payload["remaining_carb_g"] % 10 == 0
    assert payload["allergies"] == [allergen.name_en]
    email = session.execute(select(User.email).where(User.user_id == user)).scalar_one()
    assert email not in json.dumps(payload, ensure_ascii=False)


def test_consent_does_not_follow_the_user_to_another_provider(
    session: Session, integrity_conn: Connection
) -> None:
    user = make_user_profile(integrity_conn)
    settings = Settings(
        AI_ENABLED=True, AI_PROVIDER="groq", GROQ_API_KEY=SecretStr("fake")
    )
    give_consent(session, user, NOW)
    assert ai_status(session, user, NOW, settings).consent_at is None
    with pytest.raises(AiConsentRequiredError):
        consume(session, user, AiFeature.CHAT, NOW, settings)
    later = NOW + timedelta(minutes=1)
    assert give_consent(session, user, later, "groq") == later
    assert ai_status(session, user, later, settings).consent_at == later
    with pytest.raises(AiConsentRequiredError):
        require_consent(session, user, later, "gemini")
