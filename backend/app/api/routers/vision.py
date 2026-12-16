"""Dish and nutrition-label photos (v2 phase C). The image is not stored."""

from typing import Annotated

from fastapi import APIRouter, Depends, Request

from app.ai.gateway import AiDisabled, AiGateway, get_ai_gateway
from app.api.deps import AppSettings, CurrentUser, DbSession, Lang, Now, get_current_user
from app.api.errors import PROBLEM_RESPONSES, error_codes
from app.api.limiting import DEFAULT_RATE_LIMIT, limiter, plan_generation_key
from app.api.schemas.custom_plans import ImportText
from app.api.schemas.vision import LabelPer100, LabelVisionOut, MealVisionOut
from app.services.ai_access import ai_enabled
from app.services.common import InputRejectedError
from app.services.vision import (
    LabelVision,
    MealVision,
    recognize_label,
    recognize_meal,
    transcribe_plan_image,
)

router = APIRouter(tags=["vision"], dependencies=[Depends(get_current_user)])


class _AiOff:
    """Stands in when AI is off so a missing token is still 401, not 503."""

    def generate_json(self, *_args: object, **_kwargs: object) -> dict[str, object]:
        raise AiDisabled("AI features are turned off on this server")


def get_vision_gateway(settings: AppSettings) -> AiGateway:
    if not ai_enabled(settings):
        return _AiOff()  # type: ignore[return-value]
    try:
        return get_ai_gateway()
    except AiDisabled:
        return _AiOff()  # type: ignore[return-value]


Gateway = Annotated[AiGateway, Depends(get_vision_gateway)]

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


def _meal_out(result: MealVision) -> MealVisionOut:
    return MealVisionOut.model_validate(
        {
            "is_food": result.is_food,
            "dish_name_ar": result.dish_name_ar,
            "dish_name_en": result.dish_name_en,
            "confidence": result.confidence,
            "items": [
                {
                    "name_en": item.name_en,
                    "name_ar": item.name_ar,
                    "grams": item.grams,
                    "confidence": item.confidence,
                    "ingredient_id": item.ingredient_id,
                    "ingredient_label": item.ingredient_label,
                    "alternatives": [
                        {"ingredient_id": ingredient_id, "label": label}
                        for ingredient_id, label in item.alternatives
                    ],
                }
                for item in result.items
            ],
            "candidates": [
                {
                    "meal_id": candidate.meal_id,
                    "name": candidate.name,
                    "score": candidate.score,
                    "nutrition": candidate.nutrition,
                    "safety": candidate.safety,
                }
                for candidate in result.candidates
            ],
            "nutrition": result.nutrition,
            "safety": result.safety,
            "slot": result.slot,
            "model": result.model,
        }
    )


def _label_out(result: LabelVision) -> LabelVisionOut:
    return LabelVisionOut(
        name=result.name,
        is_drink=result.is_drink,
        per100=LabelPer100.model_validate(result.per100),
        model=result.model,
    )


async def _image(request: Request) -> tuple[bytes, str]:
    form = await request.form()
    try:
        upload = form.get("image")
        read = getattr(upload, "read", None)
        if upload is None or isinstance(upload, str) or read is None:
            raise InputRejectedError("image file is required")
        content_type = str(getattr(upload, "content_type", "") or "")
        data = await read()
        if not isinstance(data, bytes):
            raise InputRejectedError("image file is required")
        return data, content_type
    finally:
        await form.close()


@router.post(
    "/vision/meal",
    response_model=MealVisionOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Identify a plate from one jpeg, png or webp image of at most 2 MB. "
        "The server strips EXIF and downscales to 1024 px, then asks the vision model "
        "to name foods and estimate grams only. Nutrition and the safety verdict are "
        "computed here. The image is not stored. `model` is the id that answered "
        "(the fallback model when the primary ended in 503 or 504). "
        "candidates are the top 3 catalog meals with score at least 0.35.\n" + _ERRORS
    ),
)
@limiter.limit(DEFAULT_RATE_LIMIT, key_func=plan_generation_key)
async def recognize_meal_photo(
    request: Request,
    session: DbSession,
    user_id: CurrentUser,
    now: Now,
    settings: AppSettings,
    gateway: Gateway,
    lang: Lang,
) -> MealVisionOut:
    if not ai_enabled(settings):
        raise AiDisabled("AI features are turned off on this server")
    data, content_type = await _image(request)
    return _meal_out(
        recognize_meal(session, user_id, now, settings, gateway, data, content_type, lang)
    )


@router.post(
    "/vision/label",
    response_model=LabelVisionOut,
    responses=PROBLEM_RESPONSES,
    description=(
        "Read per-100 g values from a nutrition-label photo (jpeg, png or webp, at most 2 MB). "
        "Null means the label did not print that value. The user confirms, then "
        "POST /products/{barcode}/label saves it. The image is not stored. "
        "`model` is the id that answered.\n" + _ERRORS
    ),
)
@limiter.limit(DEFAULT_RATE_LIMIT, key_func=plan_generation_key)
async def recognize_label_photo(
    request: Request,
    session: DbSession,
    user_id: CurrentUser,
    now: Now,
    settings: AppSettings,
    gateway: Gateway,
) -> LabelVisionOut:
    if not ai_enabled(settings):
        raise AiDisabled("AI features are turned off on this server")
    data, content_type = await _image(request)
    return _label_out(recognize_label(session, user_id, now, settings, gateway, data, content_type))


@router.post(
    "/vision/custom-plan",
    response_model=ImportText,
    responses=PROBLEM_RESPONSES,
    description="Transcribe a plan photo for explicit review. Does not save or activate it.\n"
    + _ERRORS,
)
@limiter.limit(DEFAULT_RATE_LIMIT, key_func=plan_generation_key)
async def transcribe_plan_photo(
    request: Request,
    session: DbSession,
    user_id: CurrentUser,
    now: Now,
    settings: AppSettings,
    gateway: Gateway,
) -> ImportText:
    if not ai_enabled(settings):
        raise AiDisabled("AI features are turned off on this server")
    data, content_type = await _image(request)
    return ImportText(
        text=transcribe_plan_image(
            session,
            user_id,
            now,
            settings,
            gateway,
            data,
            content_type,
        )
    )
