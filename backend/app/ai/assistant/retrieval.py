"""BM25 over knowledge cards, with a reviewed-only production index."""

from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path

import yaml
from rank_bm25 import BM25Okapi

from app.ai.assistant.normalize import words

_DIR = Path(__file__).resolve().parents[3] / "data" / "knowledge"


@dataclass(frozen=True)
class KnowledgeCard:
    id: str
    title_ar: str
    body_ar: str
    title_en: str
    body_en: str
    tags: tuple[str, ...]
    conditions: tuple[str, ...]
    source_name: str
    source_url: str
    status: str


def _tokens(text: str) -> list[str]:
    return words(text)


@lru_cache(maxsize=2)
def _index(approved_only: bool) -> tuple[tuple[KnowledgeCard, ...], BM25Okapi]:
    cards: list[KnowledgeCard] = []
    for path in sorted(_DIR.glob("*.yaml")):
        loaded = yaml.safe_load(path.read_text(encoding="utf-8"))
        for raw in loaded:
            if approved_only and raw["status"] != "approved":
                continue
            cards.append(
                KnowledgeCard(
                    id=raw["id"],
                    title_ar=raw["title_ar"],
                    body_ar=raw["body_ar"],
                    title_en=raw["title_en"],
                    body_en=raw["body_en"],
                    tags=tuple(raw.get("tags") or ()),
                    conditions=tuple(raw.get("conditions") or ()),
                    source_name=raw["source_name"],
                    source_url=raw["source_url"],
                    status=raw["status"],
                )
            )
    corpus = [
        _tokens(f"{c.title_ar} {c.body_ar} {c.title_en} {c.body_en} {' '.join(c.tags)}")
        for c in cards
    ]
    return tuple(cards), BM25Okapi(corpus or [[""]])


def search(query: str, k: int = 4, *, approved_only: bool = False) -> list[KnowledgeCard]:
    """Drafts remain searchable for review, not for live assistant answers."""
    cards, index = _index(approved_only)
    if not cards:
        return []
    scores = index.get_scores(_tokens(query))
    ranked = sorted(range(len(cards)), key=lambda i: float(scores[i]), reverse=True)
    return [cards[i] for i in ranked[:k] if float(scores[i]) > 0]


def approved_card(card_id: str) -> KnowledgeCard | None:
    """Look up a reviewed source by exact ID. Never substitute a loosely related hit."""
    cards, _ = _index(True)
    return next((card for card in cards if card.id == card_id), None)
