"""High-confidence app questions get grounded, bilingual answers without the model.

Only dispatch narrowly recognized intents. The existing safety and consent checks
are performed by the chat route before this module is reached.
"""

from collections.abc import Iterator
from typing import Any

from app.ai.assistant.intents import CURRENT, NEXT, PLAN, SWAP, prompts
from app.ai.assistant.normalize import words
from app.ai.assistant.retrieval import approved_card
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
_SUMMARY = prompts(
    "كم باقي لي من السعرات اليوم",
    "كم بقي لي من السعرات اليوم",
    "كم سعرة متبقية اليوم",
    "كم باقي من سعراتي",
    "كم باقي من السعرات",
    "كم باقي من سعراتي اليوم",
    "كم باقي لي من السعرات",
    "كم تبقى من سعراتي",
    "كم باقيلي من السعرات",
    "كم سعرة باقي لي",
    "كم متبقي من السعرات",
    "كم سعراتي المتبقية",
    "السعرات المتبقية",
    "how many calories do i have left today",
    "how many calories do i have left",
    "calories left",
    "remaining calories",
    "calories remaining",
)
_GREETINGS = prompts("hi", "hello", "السلام عليكم", "مرحبا", "أهلا", "أهلا وسهلا", "هلا")
_READINGS = prompts(
    "كيف قراءتي الأخيرة",
    "ملخص قراءاتي",
    "ملخص قراءاتي هذا الأسبوع",
    "ملخص آخر 7 أيام للقراءات",
    "how was my latest reading",
    "summarize my readings",
    "my last 7 days of readings",
)
_REFERENCES = {
    "who-sodium-2012": prompts(
        "كم الملح المسموح في اليوم",
        "كم الصوديوم المسموح في اليوم",
        "كم الصوديوم المسموح",
        "كم الملح المسموح يوميا",
        "ما كمية الملح المسموح بها يوميا",
        "الملح والصوديوم",
        "how much salt is allowed a day",
        "how much salt per day",
        "daily sodium limit",
    ),
    "who-sugars-2015": prompts(
        "ما هي السكريات الحرة", "ماهي السكريات الحرة", "what are free sugars"
    ),
    "nhlbi-dash": prompts("ما هو نظام داش", "ما هو نظام dash", "what is the dash diet"),
}
# Additional meal requests for the server-only mode. The model may otherwise
# ask follow-up questions about ingredients or timing for these broader requests.
_SLOTS = {
    "BREAKFAST": prompts("شن نفطر", "اقترح لي فطور", "اقترح فطور", "suggest breakfast"),
    "LUNCH": prompts("شن نتغدى", "اقترح غداء", "اقترح لي غداء", "suggest lunch"),
    "DINNER": prompts(
        "شن نتعشى",
        "شن ناكل في العشاء",
        "اقترح عشاء",
        "اقترح لي عشاء",
        "suggest dinner",
        "what can i eat for dinner",
    ),
    "SNACK": prompts("اقترح وجبة خفيفة", "اقترح لي وجبة خفيفة", "suggest a snack"),
}


def local_help(ctx: ToolContext, text: str) -> Iterator[tuple[str, dict[str, Any]]]:
    """Finish a local turn without guessing at unsupported questions."""
    question = " ".join(words(text))
    ar = ctx.lang.startswith("ar") or any("\u0600" <= char <= "\u06ff" for char in text)
    for slot, examples in _SLOTS.items():
        if question in examples:
            yield from _tool_events(ctx, "find_meals", {"slot": slot}, "ar" if ar else "en")
            return
    yield (
        "token",
        {
            "text": (
                "لم أجد إجابة موثوقة لهذا السؤال في بيانات التطبيق. جرّب أحد الأسئلة التالية."
                if ar
                else "I couldn't verify an answer from the app data. Try one of these questions."
            )
        },
    )
    yield (
        "card",
        {
            "type": "out_of_scope",
            "suggestions": (
                [
                    "ما هي وجبات اليوم؟",
                    "كم باقي من سعراتي؟",
                    "وجبات تناسبني",
                    "كم الملح المسموح في اليوم؟",
                ]
                if ar
                else [
                    "What is my plan today?",
                    "How many calories do I have left?",
                    "Show available meals",
                    "How much salt per day?",
                ]
            ),
        },
    )
    yield "done", {}


def tool_reply(name: str, result: dict[str, Any], locale: str) -> str | None:
    ar = locale.startswith("ar")
    status = result.get("status")
    if name not in (
        "find_meals",
        "propose_swap",
        "get_today_summary",
        "get_plan_day",
        "get_readings_summary",
    ):
        return None
    if result.get("error") or status == "lookup_failed":
        return (
            "تعذّر جلب البيانات من التطبيق. حاول مرة أخرى."
            if ar
            else "Could not retrieve app data. Try again."
        )
    if name == "get_readings_summary":
        if not result.get("category_counts"):
            return (
                "لم أجد قراءات مسجلة خلال آخر 7 أيام. يمكنك مراجعة السجل للقراءات الأقدم."
                if ar
                else "No readings in the last 7 days. Check your history for older readings."
            )
        return (
            "هذه خلاصة آخر 7 أيام. افتح سجل القراءات لرؤية آخر قراءة بتفاصيلها."
            if ar
            else "This covers 7 days. Open your history for the latest reading."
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
                "لا تتوفر قيمة السعرات المتبقية. راجع هدفك اليومي والوجبات المسجلة في شاشة اليوم."
                if ar
                else "Remaining calories are unavailable. Check your target and logs on Today."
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
    if question in _READINGS:
        return _tool_events(ctx, "get_readings_summary", {"days": 7}, locale)
    for card_id, examples in _REFERENCES.items():
        if question in examples:
            card = approved_card(card_id)
            if card is None:
                return None
            body = card.body_ar if ar else card.body_en
            source = {
                "id": card.id,
                "title": card.title_ar if ar else card.title_en,
                "excerpt": body,
                "source_name": card.source_name,
                "source_url": card.source_url,
            }
            return iter(
                (("token", {"text": body}), ("sources", {"sources": [source]}), ("done", {}))
            )
    if question in _MEALS:
        return _tool_events(ctx, "find_meals", {}, locale)
    if question in _SUMMARY:
        return _tool_events(ctx, "get_today_summary", {}, locale)
    if question in PLAN:
        return _tool_events(ctx, "get_plan_day", {}, locale)
    if question in SWAP or question in NEXT or question in CURRENT:
        return _focus_events(
            ctx,
            question in SWAP,
            question in NEXT
            or (
                question in SWAP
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
    if swap and not next_only and meal.get("upcoming"):
        yield (
            "token",
            {
                "text": (
                    "لا توجد وجبة حالية غير مسجلة. لعرض البدائل اكتب «استبدل الوجبة القادمة»."
                    if ar
                    else "There is no unlogged current meal. Try “Swap my next meal” instead."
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
