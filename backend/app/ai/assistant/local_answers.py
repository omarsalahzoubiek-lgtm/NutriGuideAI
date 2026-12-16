"""High-confidence app questions get grounded, bilingual answers without the model.

Only dispatch narrowly recognized intents. The existing safety and consent checks
are performed by the chat route before this module is reached.
"""

from collections.abc import Iterator
from typing import Any

from app.ai.assistant.normalize import words
from app.ai.assistant.tools import CARD_TYPES, ToolContext, get_focus_meal, run_tool

_SLOTS_AR = {"BREAKFAST": "الفطور", "LUNCH": "الغداء", "DINNER": "العشاء", "SNACK": "وجبة خفيفة"}
_SLOTS_EN = {"BREAKFAST": "Breakfast", "LUNCH": "Lunch", "DINNER": "Dinner", "SNACK": "Snack"}
# Match complete normalized phrases, not broad words that can misroute medical questions.
_MEALS = {
    "وجبات تناسبني",
    "ما هي الوجبات المتاحه حاليا",
    "ماهي الوجبات المتاحه حاليا",
    "ما هي الوجبات التي تناسب احتياجي",
    "ماهي الوجبات التي تناسب احتياجي",
    "ما هي الوجبات التي تناسبني",
    "اعرض الوجبات المناسبه لي",
    "show available meals",
    "meals that suit me",
    "what meals are available",
}
_SWAP = {
    "الوجبه التاليه لم تعجبني كيف استبدلها",
    "الوجبه القادمه لم تعجبني كيف استبدلها",
    "الوجبه الحاليه لم تعجبني كيف استبدلها",
    "اريد استبدال الوجبه الحاليه",
    "اريد استبدال الوجبه القادمه",
    "استبدل الوجبه الحاليه",
    "استبدل الوجبه القادمه",
    "كيف استبدل الوجبه الحاليه",
    "swap my current meal",
    "swap my next meal",
}
_NEXT = {
    "شن الوجبه الجايه",
    "ما هي الوجبه القادمه",
    "ماهي الوجبه القادمه",
    "ما هي الوجبه التاليه",
    "what is my next meal",
}
_CURRENT = {
    "ما هي الوجبه الحاليه",
    "ماهي الوجبه الحاليه",
    "شن الوجبه الحاليه",
    "what is my current meal",
}
_SUMMARY = {
    "كم باقي لي من السعرات اليوم",
    "كم بقي لي من السعرات اليوم",
    "كم سعره متبقيه اليوم",
    "how many calories do i have left today",
}
_GREETINGS = {"hi", "hello", "السلام عليكم", "مرحبا", "اهلا"}
_PLAN = {
    "ما هي وجبات اليوم",
    "ماهي وجبات اليوم",
    "اعرض خطه اليوم",
    "ما هي خطتي اليوم",
    "show my meals today",
    "what is my plan today",
}


def tool_reply(name: str, result: dict[str, Any], locale: str) -> str | None:
    ar = locale.startswith("ar")
    status = result.get("status")
    if name not in ("find_meals", "propose_swap", "get_today_summary", "get_plan_day"):
        return None
    if result.get("error") or status == "lookup_failed":
        return (
            "تعذّر جلب البيانات من التطبيق. حاول مرة أخرى."
            if ar
            else "Could not retrieve app data. Try again."
        )
    if name == "find_meals":
        if status == "invalid_slot":
            return (
                "حدد نوع الوجبة: فطور أو غداء أو عشاء أو وجبة خفيفة."
                if ar
                else "Choose breakfast, lunch, dinner, or snack."
            )
        if result.get("meals"):
            return (
                "هذه وجبات مطابقة لفلاتر البحث الحالية. راجع الخيارات في البطاقة."
                if ar
                else "These meals match the current search filters. See the card."
            )
        if status == "no_active_catalog":
            return (
                "لا توجد وجبات نشطة في الكتالوج المتاح حاليًا."
                if ar
                else "There are no active meals in the available catalog."
            )
        if status == "condition_conflict":
            return (
                "تعذّر التحقق من توافق الوجبات مع القيود المسجلة. راجع إعداداتك الصحية."
                if ar
                else "Could not verify the meal constraints. Review your health settings."
            )
        return (
            "لم أجد وجبات تطابق شروط البحث الحالية. هذا لا يعني أن الكتالوج فارغ. "
            "يمكنك تحديد نوع الوجبة أو اسم طعام للبحث."
            if ar
            else "No meals matched the current filters. The catalog may still contain meals."
        )
    if name == "propose_swap":
        if result.get("options"):
            return (
                "هذه البدائل المتاحة للوجبة المحددة. اختر بديلًا وأكّد الاستبدال من البطاقة."
                if ar
                else "Choose an available alternative and confirm the swap on the card."
            )
        if status == "choose_meal":
            return (
                "أي وجبة من خطتك تريد استبدالها؟"
                if ar
                else "Which meal in your plan would you like to replace?"
            )
        return (
            "لا توجد بدائل مطابقة لشروط الاستبدال الحالية. لم تتغير خطتك."
            if ar
            else "No alternatives match the current swap rules. Your plan is unchanged."
        )
    if name == "get_plan_day":
        items = result.get("items") or []
        if not items:
            return (
                "لا توجد وجبات محفوظة في الخطة لهذا اليوم. راجع شاشة اليوم."
                if ar
                else "No saved meals were found for this day. Check Today."
            )
        labels = _SLOTS_AR if ar else _SLOTS_EN
        lines = []
        for item in items:
            slot = labels.get(item["slot"], item["slot"])
            meal_name = item.get("meal_name") or ("الاسم غير متاح" if ar else "Name unavailable")
            logged = " — تم التسجيل" if ar else " — logged"
            lines.append(f"{slot}: {meal_name}" + (logged if item.get("logged") else ""))
        header = "وجبات خطتك اليوم:" if ar else "Your planned meals today:"
        return header + "\n" + "\n".join(lines)
    if name == "get_today_summary":
        remaining = result.get("remaining_kcal")
        if remaining is None:
            return (
                "لا تتوفر قيمة السعرات المتبقية من بيانات اليوم."
                if ar
                else "Remaining calories are unavailable in today's data."
            )
        if remaining < 0:
            return (
                f"تجاوز استهلاكك هدف الطاقة اليوم بحوالي {abs(remaining)} سعرة حرارية."
                if ar
                else f"Today's energy intake is about {abs(remaining)} kcal above your target."
            )
        return (
            f"المتبقي من هدف الطاقة اليوم حوالي {remaining} سعرة حرارية."
            if ar
            else f"About {remaining} kcal remain in today's energy target."
        )
    return None


def answer_local(ctx: ToolContext, text: str) -> Iterator[tuple[str, dict[str, Any]]] | None:
    question = " ".join(words(text))
    ar = ctx.lang.startswith("ar") or any("\u0600" <= char <= "\u06ff" for char in text)
    locale = "ar" if ar else "en"
    if question in _GREETINGS:
        message = (
            "أهلًا بك. يمكنني مساعدتك في معرفة وجبات خطتك، البدائل، "
            "والسعرات المتبقية اليوم. ما سؤالك؟"
            if ar
            else "Hello. I can help with your meals, alternatives and remaining calories."
        )
        return iter((("token", {"text": message}), ("done", {})))
    if question in _MEALS:
        return _tool_events(ctx, "find_meals", {}, locale)
    if question in _SUMMARY:
        return _tool_events(ctx, "get_today_summary", {}, locale)
    if question in _PLAN:
        return _tool_events(ctx, "get_plan_day", {}, locale)
    if question in _SWAP or question in _NEXT or question in _CURRENT:
        return _focus_events(
            ctx,
            question in _SWAP,
            question in _NEXT
            or (
                question in _SWAP
                and any(word in question for word in ("التاليه", "القادمه", "next"))
            ),
            locale,
        )
    return None


def _tool_events(
    ctx: ToolContext, name: str, args: dict[str, Any], locale: str
) -> Iterator[tuple[str, dict[str, Any]]]:
    result = run_tool(ctx, name, args)
    card = CARD_TYPES.get(name)
    if card and not result.get("error") and result.get("status") != "lookup_failed":
        payload = {"type": card, "tool": name, **result}
        if name == "find_meals":
            payload["title"] = "نتائج البحث" if locale == "ar" else "Search results"
        yield "card", payload
    reply = tool_reply(name, result, locale)
    if reply is not None:
        yield "token", {"text": reply}
    yield "done", {}


def _focus_events(
    ctx: ToolContext, swap: bool, next_only: bool, locale: str
) -> Iterator[tuple[str, dict[str, Any]]]:
    ar = locale == "ar"
    try:
        meal = get_focus_meal(ctx, upcoming_only=next_only)
    except Exception:
        yield (
            "token",
            {
                "text": (
                    "تعذّر جلب بيانات الوجبة من الخطة."
                    if ar
                    else "Could not retrieve the meal from your plan."
                )
            },
        )
        yield "done", {}
        return
    if meal is None:
        yield (
            "token",
            {
                "text": (
                    "لم أجد وجبة حالية أو قادمة في مواعيد خطتك. افتح شاشة اليوم "
                    "لتحديد الوجبة المطلوبة."
                    if ar
                    else "No current or upcoming timed meal was found. Choose one on Today."
                )
            },
        )
        yield "done", {}
        return
    if swap:
        # Never modify the plan here; the existing confirmation path owns the write.
        yield from _tool_events(ctx, "propose_swap", {"plan_item_id": meal["plan_item_id"]}, locale)
        return
    slot = (_SLOTS_AR if ar else _SLOTS_EN).get(meal["slot"], meal["slot"])
    name = meal.get("meal_name") or slot
    if ar:
        label = "وجبتك القادمة" if meal["upcoming"] else "وجبتك الحالية"
        message = f"{label}: {name} ({slot})، موعدها {meal['date']} الساعة {meal['starts_at']}."
    else:
        label = "Next meal" if meal["upcoming"] else "Current meal"
        message = f"{label}: {name} ({slot}), scheduled for {meal['date']} at {meal['starts_at']}."
    yield "token", {"text": message}
    yield "done", {}
