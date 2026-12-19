"""Keyword scope check. The system prompt repeats the same boundary to the model.

In-scope words are matched with spelling tolerance (normalize.py), because a
wrong "in scope" only sends the question to the model, which refuses off-topic
questions itself. Out-of-scope words stay exact after normalization, so a typo
never turns a food question into a refusal.
"""

import re

from app.ai.assistant.normalize import has_word, normalize, words

_IN_WORDS = (
    "اكل",
    "ناكل",
    "طعام",
    "وجبه",
    "فطور",
    "غداء",
    "غدا",
    "عشاء",
    "عشا",
    "نتعشي",
    "خفيفه",
    "سعره",
    "سعرات",
    "صوديوم",
    "ملح",
    "سكر",
    "كربوهيدرات",
    "بروتين",
    "دهون",
    "الياف",
    "ضغط",
    "سكري",
    "وزن",
    "رجيم",
    "وصفه",
    "طبخ",
    "نطبخ",
    "منتج",
    "باركود",
    "خطه",
    "استبدل",
    "بدل",
    "سجل",
    "مويه",
    "ماء",
    "meal",
    "food",
    "calorie",
    "calories",
    "sodium",
    "sugar",
    "recipe",
    "cook",
    "product",
    "plan",
    "swap",
    "dinner",
    "lunch",
    "breakfast",
    "protein",
    "water",
)
_OUT = re.compile(r"طقس|مباراه|كوره|كره|سياسه|دولار|سعر الصرف|weather|football|politics|stock")


def classify(text: str) -> tuple[bool, float]:
    """(in_scope, score). A later classifier can replace this without changing callers."""
    in_scope = has_word(words(text), _IN_WORDS)
    if _OUT.search(normalize(text)) and not in_scope:
        return False, 0.9
    if in_scope:
        return True, 0.8
    return True, 0.4


SUGGESTIONS: tuple[str, ...] = (
    "كم الصوديوم المسموح في اليوم؟",
    "شن ناكل في العشاء؟",
    "ما هي وجبات اليوم؟",
)
