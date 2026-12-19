"""Answer narrow private-plan questions locally; never send private recipe labels to AI."""

from datetime import datetime
from typing import Any

from sqlalchemy.orm import Session

from app.ai.assistant.intents import CURRENT, NEXT, PLAN, SWAP
from app.ai.assistant.normalize import words
from app.services.consumption import local_date
from app.services.custom_plan_selection import active_custom_day
from app.services.custom_plans import day_out

_PROGRESS = {"كم انجزت من خطتي", "كم وجبه اكلت اليوم", "تقدمي اليوم", "my plan progress"}
_PRIVATE = PLAN | _PROGRESS | NEXT | CURRENT | SWAP


def is_custom_plan_question(text: str) -> bool:
    return " ".join(words(text)) in _PRIVATE


def custom_plan_answer(
    session: Session, user_id: int, now: datetime, locale: str, text: str
) -> list[tuple[str, dict[str, Any]]] | None:
    question = " ".join(words(text))
    if question not in _PRIVATE:
        return None
    row = active_custom_day(session, user_id, local_date(session, user_id, now))
    if row is None:
        return None
    ar = locale.startswith("ar") or any("\u0600" <= char <= "\u06ff" for char in text)
    view = day_out(session, row)
    if question in SWAP:
        message = (
            "يمكنك تعديل وجبة غير مسجلة بعد مراجعة التحذيرات. التعديلات ليست معتمدة من الأخصائي، "
            "ولن أغير خطتك تلقائيًا."
            if ar
            else "You can edit an unlogged meal after reviewing warnings. "
            "Changes are not dietitian-approved. "
            "I will not change your plan automatically."
        )
    elif question in NEXT or question in CURRENT:
        items = [item for item in view.items if item.log_id is None]
        if not items:
            message = "لا توجد وجبات غير مسجلة اليوم." if ar else "No unlogged meals today."
        else:
            message = (
                "الوجبات غير المسجلة (حسب ترتيب الجدول): "
                if ar
                else "Unlogged meals in schedule order: "
            ) + ", ".join(
                item.meal.name + (" (" + item.clock_time + ")" if item.clock_time else "")
                for item in items
            )
    else:
        source = (
            ("الأخصائي (أدخلها المستخدم)" if view.source == "NUTRITIONIST" else "شخصية")
            if ar
            else ("dietitian (user-entered)" if view.source == "NUTRITIONIST" else "personal")
        )
        lines = [
            f"خطة {source}: {view.name}" if ar else f"Plan ({source}): {view.name}",
            f"الوجبات المسجلة: {view.completed}/{view.total}"
            if ar
            else f"Logged meals: {view.completed}/{view.total}",
        ]
        if question in PLAN:
            lines.extend(
                item.meal.name + (" (" + item.clock_time + ")" if item.clock_time else "")
                for item in view.items
            )
        kcal = view.totals.kcal
        lines.append(
            ("السعرات المخططة غير مكتملة." if ar else "Planned calories are incomplete.")
            if kcal is None
            else (f"السعرات المخططة: {kcal:g}" if ar else f"Planned calories: {kcal:g} kcal")
        )
        if view.target_kcal is not None:
            lines.append(
                f"هدف الخطة المنفصل: {view.target_kcal:g}"
                if ar
                else f"Separate plan target: {view.target_kcal:g} kcal"
            )
        message = "\n".join(lines)
    return [("token", {"text": message}), ("done", {})]
