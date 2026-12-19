"""Assistant chat (SSE), feedback, and transcription. Message text is not logged."""

import json
from collections.abc import Iterator
from typing import Annotated, Any

from fastapi import APIRouter, Depends, Header, Request
from starlette.concurrency import run_in_threadpool
from starlette.responses import StreamingResponse

from app.ai.assistant.custom_plan_answers import is_custom_plan_question
from app.ai.assistant.pipeline import answer, app_answer, decide, guarded, open_quota
from app.ai.gateway import AiDisabled, AiGateway, MediaPart, generate_with_fallback, get_ai_gateway
from app.api.deps import AppSettings, CurrentUser, DbSession, Lang, Now, get_current_user
from app.api.errors import PROBLEM_RESPONSES, error_codes
from app.api.limiting import DEFAULT_RATE_LIMIT, limiter, plan_generation_key
from app.api.schemas.assistant import ChatIn, FeedbackIn, FeedbackOut, TranscriptOut
from app.db.models import AssistantFeedback
from app.services.ai_access import AiFeature, ai_enabled, consume, require_adult, require_consent
from app.services.common import InputRejectedError

router = APIRouter(tags=["assistant"], dependencies=[Depends(get_current_user)])

_AUDIO = frozenset({"audio/mp4", "audio/m4a", "audio/wav", "audio/webm", "audio/mpeg"})
_MAX_AUDIO = 1_000_000
_MAX_SECONDS = 60

_ERRORS = error_codes(
    "UNAUTHORIZED",
    "PROFILE_NOT_FOUND",
    "VALIDATION_ERROR",
    "AI_DISABLED",
    "AI_CONSENT_REQUIRED",
    "AI_AGE_RESTRICTED",
    "AI_QUOTA_EXCEEDED",
    "AI_BUSY",
    "AI_UNAVAILABLE",
    "AI_BLOCKED",
)


class _AiOff:
    def generate_json(self, *_args: object, **_kwargs: object) -> dict[str, object]:
        raise AiDisabled("AI features are turned off on this server")

    def stream_chat(self, *_args: object, **_kwargs: object) -> Iterator[object]:
        raise AiDisabled("AI features are turned off on this server")
        yield  # pragma: no cover


def get_assistant_gateway(settings: AppSettings) -> AiGateway:
    if not ai_enabled(settings):
        return _AiOff()  # type: ignore[return-value]
    try:
        return get_ai_gateway()
    except AiDisabled:
        return _AiOff()  # type: ignore[return-value]


Gateway = Annotated[AiGateway, Depends(get_assistant_gateway)]


def _sse(events: Iterator[tuple[str, dict[str, Any]]]) -> Iterator[str]:
    for name, data in events:
        yield f"event: {name}\ndata: {json.dumps(data, ensure_ascii=False)}\n\n"


@router.post(
    "/assistant/chat",
    responses=PROBLEM_RESPONSES,
    description=(
        "Server-sent events: token, card, sources, done, error. "
        "Red-flag and out-of-scope turns do not call the model. "
        "The 25s budget is the wait for the first token or tool call. "
        "Message text is not stored.\n" + _ERRORS
    ),
)
@limiter.limit(DEFAULT_RATE_LIMIT, key_func=plan_generation_key)
def chat(
    body: ChatIn,
    request: Request,
    session: DbSession,
    user_id: CurrentUser,
    now: Now,
    settings: AppSettings,
    gateway: Gateway,
    mode: Annotated[
        str | None,
        Header(
            alias="X-Assistant-Mode",
            description="Use local for adult app-only answers with no AI provider or prior turns.",
        ),
    ] = None,
) -> StreamingResponse:
    del request
    text = body.messages[-1].text
    if decide(text).kind != "chat":
        return StreamingResponse(_sse(guarded(text, body.locale)), media_type="text/event-stream")
    # A local turn is explicitly requested per message and can never fall
    # through to an external provider, even if server settings change mid-chat.
    if mode not in (None, "local"):
        raise InputRejectedError("Unsupported assistant mode")
    local_only = mode == "local"
    if local_only:
        require_adult(session, user_id, now)
    else:
        if not ai_enabled(settings):
            raise AiDisabled("AI features are turned off on this server")
        require_consent(session, user_id, now, settings.AI_PROVIDER)
    local = app_answer(session, user_id, now, body.locale, text, local_only=local_only)
    if local is not None:
        return StreamingResponse(_sse(local), media_type="text/event-stream")
    if local_only:
        raise AiDisabled("External answers are disabled for this turn")
    grant = open_quota(session, user_id, now, settings)
    # A private-plan reply may contain names and schedule details. Do not forward
    # previous assistant replies containing these to a provider.
    history = [(message.role, message.text) for message in body.messages]
    from app.services.consumption import local_date
    from app.services.custom_plan_selection import active_custom_day

    if active_custom_day(session, user_id, local_date(session, user_id, now)) is not None or any(
        role == "user" and is_custom_plan_question(message) for role, message in history[:-1]
    ):
        history = [history[-1]]
    return StreamingResponse(
        _sse(answer(session, user_id, history, body.locale, now, gateway, settings, grant)),
        media_type="text/event-stream",
    )


@router.post(
    "/assistant/feedback",
    response_model=FeedbackOut,
    responses=PROBLEM_RESPONSES,
    description="Store a thumbs rating. The message text is not sent and not stored.\n" + _ERRORS,
)
@limiter.limit(DEFAULT_RATE_LIMIT, key_func=plan_generation_key)
def submit_feedback(
    body: FeedbackIn,
    request: Request,
    session: DbSession,
    user_id: CurrentUser,
) -> FeedbackOut:
    del request
    session.add(
        AssistantFeedback(
            user_id=user_id,
            message_id=body.message_id,
            rating=body.rating,
            reason=body.reason,
        )
    )
    session.commit()
    return FeedbackOut(stored=True)


@router.post(
    "/assistant/transcribe",
    response_model=TranscriptOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Turn one short recording into text for the user to review. "
        "Counted as a chat. The audio is not stored. At most 60 seconds and 1 MB.\n" + _ERRORS
    ),
)
@limiter.limit(DEFAULT_RATE_LIMIT, key_func=plan_generation_key)
async def transcribe(
    request: Request,
    session: DbSession,
    user_id: CurrentUser,
    now: Now,
    settings: AppSettings,
    gateway: Gateway,
    lang: Lang,
) -> TranscriptOut:
    if not ai_enabled(settings):
        raise AiDisabled("AI features are turned off on this server")
    require_consent(session, user_id, now, settings.AI_PROVIDER)
    form = await request.form()
    try:
        upload = form.get("audio")
        read = getattr(upload, "read", None)
        if upload is None or isinstance(upload, str) or read is None:
            raise InputRejectedError("audio file is required")
        content_type = str(getattr(upload, "content_type", "") or "").split(";")[0]
        if content_type not in _AUDIO:
            raise InputRejectedError("audio must be mp4, m4a, wav, webm or mpeg")
        data = await read(_MAX_AUDIO + 1)
        if not isinstance(data, bytes) or not data or len(data) > _MAX_AUDIO:
            raise InputRejectedError("audio must be between 1 byte and 1 MB")
        try:
            seconds = float(str(form.get("duration_seconds")))
        except ValueError:
            raise InputRejectedError("audio duration is required in seconds") from None
        if not 0 < seconds <= _MAX_SECONDS:
            raise InputRejectedError("audio must be at most 60 seconds")
    finally:
        await form.close()
    grant = consume(session, user_id, AiFeature.CHAT, now, settings)
    session.commit()
    try:
        # Keep synchronous provider I/O off the FastAPI event loop.
        payload, _model = await run_in_threadpool(
            generate_with_fallback,
            gateway,
            model=settings.ai_transcribe_model,
            fallback=settings.ai_fallback_model,
            system="Transcribe the speech. Return JSON.",
            parts=[MediaPart(data, content_type, speech_language=lang)],
            response_schema={
                "type": "object",
                "properties": {"text": {"type": "string"}},
                "required": ["text"],
            },
            budget_seconds=settings.GEMINI_REQUEST_BUDGET_SECONDS,
        )
        text = payload.get("text")
        if not isinstance(text, str) or not text.strip():
            raise InputRejectedError("the transcription was empty")
        return TranscriptOut(text=text.strip())
    except Exception:
        from app.services.ai_access import release

        release(session, user_id, grant)
        session.commit()
        raise
