"""Keep the private-plan and ordinary plan routes on the same normalized prompts."""

from app.ai.assistant.normalize import words


def prompts(*examples: str) -> frozenset[str]:
    return frozenset(" ".join(words(text)) for text in examples)


PLAN = prompts(
    "ما هي وجبات اليوم",
    "ماهي وجبات اليوم",
    "اعرض خطة اليوم",
    "ما هي خطتي اليوم",
    "اشرح خطتي",
    "اشرح خطتي الغذائية",
    "خطتي اليوم",
    "وجبات اليوم",
    "شن ناكل اليوم",
    "show my meals today",
    "what is my plan today",
    "explain my plan",
    "today's meals",
)
NEXT = prompts(
    "شن الوجبة الجاية",
    "ما هي الوجبة القادمة",
    "ماهي الوجبة القادمة",
    "ما هي الوجبة التالية",
    "وجبتك القادمة",
    "شن وجبتي الجاية",
    "ما هي وجبتي القادمة",
    "what is my next meal",
    "what's the next meal",
    "what is the next meal",
    "next meal",
)
CURRENT = prompts(
    "ما هي الوجبة الحالية",
    "ماهي الوجبة الحالية",
    "شن الوجبة الحالية",
    "ما هي وجبتي الحالية",
    "what is my current meal",
)
SWAP = prompts(
    "الوجبة التالية لم تعجبني كيف استبدلها",
    "الوجبة القادمة لم تعجبني كيف استبدلها",
    "الوجبة الحالية لم تعجبني كيف استبدلها",
    "أريد استبدال الوجبة الحالية",
    "أريد استبدال الوجبة القادمة",
    "استبدل الوجبة الحالية",
    "استبدل الوجبة القادمة",
    "كيف أستبدل الوجبة الحالية",
    "ما بدائل وجبتي الحالية",
    "بدائل وجبتي الحالية",
    "swap my current meal",
    "swap my next meal",
    "what are my current meal alternatives",
)
