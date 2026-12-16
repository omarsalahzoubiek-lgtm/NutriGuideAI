"""Committed Alembic migrations are immutable (§20.1, Decision #73). No database needed."""

import hashlib
from pathlib import Path

import pytest

VERSIONS_DIR = Path(__file__).resolve().parents[1] / "alembic" / "versions"

# A new migration records its hash here in the same commit (§20.1).
MIGRATION_SHA256: dict[str, str] = {
    "0001_initial_schema.py": "ffd95272e80226bb973b03b214a7d304ad0f8862c7569307b62b99d4258acda6",
    "0002_meal_plan_items_unique_slot.py": (
        "f2f0c45c7679470be517f07815e791278b5e5cbd1a0b39c09aea42391304ff62"
    ),
    "0003_codes_variants_optional_qc.py": (
        "75371f5d06195665c308a57efd8c95504948a770b211b18ce712e86ef00fc6fe"
    ),
    "0004_ingredient_code_restriction_source.py": (
        "9014f489970c9b63dfbd84b919368bd5174addf3f4aed2158925a6647ba43793"
    ),
    "0005_wake_sleep_meal_prefs_meal_steps.py": (
        "46f2a392b71a9eeb608b6be7f3abe1aca283ebffa54b287600ff6648d6c85627"
    ),
    "0006_drop_physiological_status.py": (
        "709abaaf42cbb59c9101bed6ba2d4b90f4a96ebbb686f4806663e00073f84e75"
    ),
    "0007_smart_assistant.py": ("ec0795278b8c6ecc1ceee20d973626fd0829d750b8affb95b605ec3d5b74ef36"),
    "0008_assistant_feedback.py": (
        "8287a0e028f56fd3b0160415bdbf0e0212618ecc1944ba11b1ce4a33129e086c"
    ),
    "0009_adaptive_calories_ramadan.py": (
        "7b2d1fc6ce33f3457631911272e96f2965a01092734ece3bbc89345d494df528"
    ),
    "0010_daily_lessons.py": ("f0a3b340d853544df6e7b681bd9b7156e461aab274c9be799371e23ba29cdbd2"),
    "0011_ai_consent_provider.py": (
        "4d70f1c70d777fbca1b14157193a2717c675a8c85082e5b29863138511c83c8d"
    ),
    "0012_custom_meals.py": "a286317d3ae49e44e28e8fb7473a0f1b98616b21147ae6930d4cabd05f84d992",
    "0013_custom_meal_logging.py": (
        "dd7d087f106ba77da1c853e4b7db618ae6e118a02dbc9c8365afd26795515aba"
    ),
    "0014_custom_plans.py": "0b4c2b57bc564b0936d90e4464af7ddccaaf11ba98b7235a46e7e89cf1f9e5fc",
}

EDITED_MESSAGE = (
    "Committed migrations must never be edited; create a new revision instead "
    "(PROJECT_CONTEXT §20.1)."
)


def test_every_migration_file_has_a_recorded_hash() -> None:
    on_disk = {path.name for path in VERSIONS_DIR.glob("*.py")}
    recorded = set(MIGRATION_SHA256)
    assert on_disk == recorded, (
        f"without a recorded hash: {sorted(on_disk - recorded)}; "
        f"recorded but missing: {sorted(recorded - on_disk)}"
    )


@pytest.mark.parametrize("file_name", sorted(MIGRATION_SHA256))
def test_migration_file_unchanged(file_name: str) -> None:
    path = VERSIONS_DIR / file_name
    assert path.is_file(), f"{file_name} is missing from {VERSIONS_DIR}"
    actual = hashlib.sha256(path.read_bytes()).hexdigest()
    assert actual == MIGRATION_SHA256[file_name], (
        f"{file_name}: SHA-256 {actual} != recorded {MIGRATION_SHA256[file_name]}. "
        + EDITED_MESSAGE
    )
