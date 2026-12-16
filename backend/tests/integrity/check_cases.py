"""CHECK constraint cases: one accepted boundary and one rejection per constraint."""

from __future__ import annotations

from collections.abc import Callable, Mapping
from dataclasses import dataclass, field
from datetime import UTC, date, datetime, time
from typing import Any
from uuid import uuid4

from sqlalchemy.engine import Connection

from tests.builders import (
    make_custom_plan_item,
    make_dietary_tag,
    make_food,
    make_health_condition,
    make_meal,
    make_meal_plan,
    make_meal_plan_item,
    make_nutrient,
    make_user,
)
from tests.test_models_metadata import ENUM_COLUMNS

Overrides = Mapping[str, Any] | Callable[[Connection], dict[str, Any]]


@dataclass(frozen=True)
class CheckCase:
    table: str
    positive: Overrides = field(default_factory=dict)
    negative: Overrides = field(default_factory=dict)


def resolve(overrides: Overrides, conn: Connection) -> dict[str, Any]:
    if callable(overrides):
        return overrides(conn)
    return dict(overrides)


ENUM_INVALID = "NOT_A_VALID_ENUM_VALUE"
# Extra columns so an out-of-set enum doesn't fail a different CHECK first.
ENUM_ROW_EXTRAS: dict[tuple[str, str], Overrides] = {
    ("user_profiles", "goal_type"): {"target_weight_kg": 70, "weekly_rate_kg": 0.5},
    ("health_readings", "glucose_context"): {"kind": "GLUCOSE"},
    ("product_cache", "source"): lambda conn: {"owner_user_id": make_user(conn)},
}


def _with_extras(column: str, value: str, extras: Overrides) -> Overrides:
    return lambda conn: {column: value, **resolve(extras, conn)}


def _enum_cases() -> dict[str, CheckCase]:
    cases: dict[str, CheckCase] = {}
    for (table_name, column), enum_cls in ENUM_COLUMNS.items():
        name = f"ck_{table_name}_{column}_valid"
        extras = ENUM_ROW_EXTRAS.get((table_name, column), {})
        cases[name] = CheckCase(
            table=table_name,
            positive=_with_extras(column, next(iter(enum_cls)).value, extras),
            negative=_with_extras(column, ENUM_INVALID, extras),
        )
    return cases


def _food_log(conn: Connection, **extra: Any) -> dict[str, Any]:
    return {
        "meal_id": None,
        "food_id": make_food(conn),
        "servings_consumed": None,
        "grams_consumed": 50,
        **extra,
    }


def _plan_item_on_food(conn: Connection) -> dict[str, Any]:
    return _food_log(conn, plan_item_id=make_meal_plan_item(conn), meal_id=None)


def _dish_log(**extra: Any) -> dict[str, Any]:
    return {
        "meal_id": None,
        "food_id": None,
        "servings_consumed": None,
        "grams_consumed": 250,
        "entry_group": uuid4(),
        "entry_label": "طبق",
        **extra,
    }


def _label_scan(conn: Connection, **extra: Any) -> dict[str, Any]:
    return {"source": "LABEL_SCAN", "owner_user_id": make_user(conn), **extra}


def _issued_and_expired_equal(_conn: Connection) -> dict[str, Any]:
    ts = datetime(2026, 1, 1, tzinfo=UTC)
    return {"issued_at": ts, "expires_at": ts}


def _custom_log(**overrides: Any) -> dict[str, Any]:
    return {
        "is_custom": True,
        "meal_id": None,
        "food_id": None,
        "plan_item_id": None,
        "entry_label": "Private meal",
        "entry_group": uuid4(),
        "servings_consumed": 1,
        "grams_consumed": None,
        **overrides,
    }


CHECK_CASES: dict[str, CheckCase] = {
    **_enum_cases(),
    "ck_custom_plans_source_valid": CheckCase(
        "custom_plans", {"source": "USER"}, {"source": "OTHER"}
    ),
    "ck_custom_plan_days_source_valid": CheckCase(
        "custom_plan_days", {"source": "NUTRITIONIST"}, {"source": "OTHER"}
    ),
    "ck_custom_plan_items_slot_valid": CheckCase(
        "custom_plan_items", {"slot": "SNACK"}, {"slot": "OTHER"}
    ),
    "ck_custom_plan_items_servings_valid": CheckCase(
        "custom_plan_items", {"servings": 0.001}, {"servings": 0}
    ),
    "ck_consumption_logs_custom_meal_fields": CheckCase(
        "consumption_logs",
        positive=lambda _conn: _custom_log(),
        negative=lambda _conn: _custom_log(servings_consumed=None, grams_consumed=20),
    ),
    "ck_consumption_logs_custom_item_needs_custom": CheckCase(
        "consumption_logs",
        positive=lambda conn: _custom_log(custom_plan_item_id=make_custom_plan_item(conn)),
        negative=lambda conn: {
            "custom_plan_item_id": make_custom_plan_item(conn),
            "is_custom": False,
        },
    ),
    "ck_condition_nutrient_limits_at_least_one_limit": CheckCase(
        table="condition_nutrient_limits",
        positive={"max_per_day": 1, "max_per_meal": None, "min_per_day": None},
        negative={"max_per_day": None, "max_per_meal": None, "min_per_day": None},
    ),
    "ck_condition_nutrient_limits_min_le_max": CheckCase(
        table="condition_nutrient_limits",
        positive={"min_per_day": 10, "max_per_day": 10},
        negative={"min_per_day": 11, "max_per_day": 10},
    ),
    "ck_condition_nutrient_limits_values_non_negative": CheckCase(
        table="condition_nutrient_limits",
        positive={"max_per_meal": 0},
        negative={"max_per_meal": -0.001},
    ),
    "ck_condition_nutrient_limits_percent_max_100": CheckCase(
        table="condition_nutrient_limits",
        positive={"limit_basis": "PERCENT_ENERGY", "max_per_day": 100},
        negative={"limit_basis": "PERCENT_ENERGY", "max_per_day": 150},
    ),
    "ck_condition_tag_restrictions_max_servings_only_for_limit": CheckCase(
        table="condition_tag_restrictions",
        positive={"restriction_type": "AVOID", "max_servings_per_week": None},
        negative={"restriction_type": "AVOID", "max_servings_per_week": 1},
    ),
    "ck_condition_tag_restrictions_max_servings_positive": CheckCase(
        table="condition_tag_restrictions",
        positive={"restriction_type": "LIMIT", "max_servings_per_week": 1},
        negative={"restriction_type": "LIMIT", "max_servings_per_week": 0},
    ),
    "ck_ingredients_code_format": CheckCase(
        table="ingredients",
        positive={"code": "EGG"},
        negative={"code": "egg"},
    ),
    "ck_foods_basis_grams_100": CheckCase(
        table="foods",
        positive={"basis_grams": 100},
        negative={"basis_grams": 99},
    ),
    "ck_food_nutrients_amount_non_negative": CheckCase(
        table="food_nutrients",
        positive={"amount_per_100g": 0},
        negative={"amount_per_100g": -0.001},
    ),
    "ck_portions_food_gram_weight_positive": CheckCase(
        table="portions_food",
        positive={"gram_weight": 0.001},
        negative={"gram_weight": 0},
    ),
    "ck_ingredient_aliases_lang_iso639_1": CheckCase(
        table="ingredient_aliases",
        positive={"lang": "ar"},
        negative={"lang": "AR"},
    ),
    "ck_ingredient_aliases_confidence_range": CheckCase(
        table="ingredient_aliases",
        positive={"confidence": 0},
        negative={"confidence": 1.001},
    ),
    "ck_meals_servings_positive": CheckCase(
        table="meals",
        positive={"servings": 1},
        negative={"servings": 0},
    ),
    "ck_meals_total_grams_positive": CheckCase(
        table="meals",
        positive={"total_grams": 0.001},
        negative={"total_grams": 0},
    ),
    "ck_meals_default_lang_iso639_1": CheckCase(
        table="meals",
        positive={"default_lang": "en"},
        negative={"default_lang": "EN"},
    ),
    "ck_meals_yield_factor_range": CheckCase(
        table="meals",
        positive={"weight_method": "YIELD_FACTOR", "yield_factor": 3},
        negative={"weight_method": "YIELD_FACTOR", "yield_factor": 3.001},
    ),
    "ck_meals_yield_factor_only_for_yield_method": CheckCase(
        table="meals",
        positive={"weight_method": "WEIGHED", "yield_factor": None},
        negative={"weight_method": "WEIGHED", "yield_factor": 1},
    ),
    "ck_meal_ingredients_grams_positive": CheckCase(
        table="meal_ingredients",
        positive={"grams": 0.001},
        negative={"grams": 0},
    ),
    "ck_meal_ingredients_position_min_1": CheckCase(
        table="meal_ingredients",
        positive={"position": 1},
        negative={"position": 0},
    ),
    "ck_meal_ingredients_mapping_confidence_range": CheckCase(
        table="meal_ingredients",
        positive={"mapping_confidence": 1},
        negative={"mapping_confidence": -0.001},
    ),
    "ck_meal_nutrients_amount_per_serving_non_negative": CheckCase(
        table="meal_nutrients",
        positive={"amount_per_serving": 0},
        negative={"amount_per_serving": -1},
    ),
    "ck_meal_nutrients_amount_per_100g_non_negative": CheckCase(
        table="meal_nutrients",
        positive={"amount_per_100g": 0},
        negative={"amount_per_100g": -0.001},
    ),
    "ck_meal_tags_rule_version_only_derived": CheckCase(
        table="meal_tags",
        positive={"source": "DERIVED", "rule_version": "tags_v1"},
        negative={"source": "MANUAL", "rule_version": "tags_v1"},
    ),
    "ck_meal_translations_lang_iso639_1": CheckCase(
        table="meal_translations",
        positive={"lang": "ar"},
        negative={"lang": "AR"},
    ),
    "ck_users_email_lowercase": CheckCase(
        table="users",
        positive={"email": "ok@example.com"},
        negative={"email": "A@x.com"},
    ),
    "ck_user_profiles_height_range": CheckCase(
        table="user_profiles",
        positive={"height_cm": 100},
        negative={"height_cm": 99.999},
    ),
    "ck_user_profiles_target_weight_range": CheckCase(
        table="user_profiles",
        positive={"target_weight_kg": 30},
        negative={"target_weight_kg": 29.999},
    ),
    "ck_user_profiles_weekly_rate_range": CheckCase(
        table="user_profiles",
        positive={"weekly_rate_kg": 1.0},
        negative={"weekly_rate_kg": 1.5},
    ),
    "ck_user_profiles_water_goal_range": CheckCase(
        table="user_profiles",
        positive={"water_goal_ml": 500},
        negative={"water_goal_ml": 100},
    ),
    "ck_user_profiles_goal_requires_target": CheckCase(
        table="user_profiles",
        positive={"goal_type": "LOSE", "target_weight_kg": 70, "weekly_rate_kg": 0.5},
        negative={"goal_type": "LOSE", "target_weight_kg": None, "weekly_rate_kg": None},
    ),
    "ck_user_profiles_wake_sleep_differ": CheckCase(
        table="user_profiles",
        positive={"wake_time": time(7, 0), "sleep_time": time(23, 0)},
        negative={"wake_time": time(7, 0), "sleep_time": time(7, 0)},
    ),
    "ck_meals_dish_form_valid": CheckCase(
        table="meals",
        positive={"dish_form": "ONE_DISH"},
        negative={"dish_form": "BOWL"},
    ),
    "ck_meal_steps_position_positive": CheckCase(
        table="meal_steps",
        positive={"position": 1},
        negative={"position": 0},
    ),
    "ck_meal_steps_text_not_blank": CheckCase(
        table="meal_steps",
        positive={"text": "chop the onion"},
        negative={"text": "  "},
    ),
    "ck_meal_steps_lang_iso639_1": CheckCase(
        table="meal_steps",
        positive={"lang": "ar"},
        negative={"lang": "AR"},
    ),
    "ck_user_meal_prefs_stance_valid": CheckCase(
        table="user_meal_prefs",
        positive={"stance": "LIKE"},
        negative={"stance": "EXCLUDE"},
    ),
    "ck_user_interactions_value_range": CheckCase(
        table="user_interactions",
        positive={"event_type": "RATE", "value": 1},
        negative={"event_type": "VIEW", "value": 6},
    ),
    "ck_user_interactions_rate_requires_value": CheckCase(
        table="user_interactions",
        positive={"event_type": "RATE", "value": 5},
        negative={"event_type": "RATE", "value": None},
    ),
    "ck_meal_plans_date_range": CheckCase(
        table="meal_plans",
        positive={"date_from": date(2026, 1, 1), "date_to": date(2026, 1, 1)},
        negative={"date_from": date(2026, 1, 2), "date_to": date(2026, 1, 1)},
    ),
    "ck_meal_plan_items_day_index_non_negative": CheckCase(
        table="meal_plan_items",
        positive={"day_index": 0},
        negative={"day_index": -1},
    ),
    "ck_meal_plan_items_servings_multiplier_step": CheckCase(
        table="meal_plan_items",
        positive={"servings_multiplier": 0.5},
        negative={"servings_multiplier": 0.7},
    ),
    "ck_consumption_logs_one_target_or_dish": CheckCase(
        table="consumption_logs",
        positive=lambda _conn: _dish_log(),
        negative={
            "meal_id": None,
            "food_id": None,
            "servings_consumed": None,
            "grams_consumed": 50,
        },
    ),
    "ck_consumption_logs_dish_requires_grams": CheckCase(
        table="consumption_logs",
        positive=lambda _conn: _dish_log(grams_consumed=0.001),
        negative=lambda _conn: _dish_log(grams_consumed=None),
    ),
    "ck_consumption_logs_meal_requires_servings": CheckCase(
        table="consumption_logs",
        positive={"servings_consumed": 0.001, "grams_consumed": None},
        negative={"servings_consumed": 0, "grams_consumed": None},
    ),
    "ck_consumption_logs_food_requires_grams": CheckCase(
        table="consumption_logs",
        positive=lambda conn: _food_log(conn, grams_consumed=0.001),
        negative=lambda conn: _food_log(conn, grams_consumed=0),
    ),
    "ck_consumption_logs_plan_item_needs_meal": CheckCase(
        table="consumption_logs",
        positive=lambda conn: {
            "plan_item_id": make_meal_plan_item(conn),
            "meal_id": make_meal(conn),
            "food_id": None,
            "servings_consumed": 1,
            "grams_consumed": None,
        },
        negative=_plan_item_on_food,
    ),
    "ck_consumption_logs_entry_group_not_meal": CheckCase(
        table="consumption_logs",
        positive=lambda conn: _food_log(conn, entry_group=uuid4()),
        negative=lambda conn: {
            "meal_id": make_meal(conn),
            "food_id": None,
            "servings_consumed": 1,
            "grams_consumed": None,
            "entry_group": uuid4(),
        },
    ),
    "ck_consumption_logs_entry_label_needs_group": CheckCase(
        table="consumption_logs",
        positive=lambda conn: _food_log(conn, entry_group=uuid4(), entry_label="طبق"),
        negative={"entry_label": "طبق", "entry_group": None},
    ),
    "ck_weight_logs_weight_range": CheckCase(
        table="weight_logs",
        positive={"weight_kg": 20},
        negative={"weight_kg": 19.999},
    ),
    "ck_user_targets_valid_to_after_from": CheckCase(
        table="user_targets",
        positive={
            "valid_from": datetime(2026, 1, 1, tzinfo=UTC),
            "valid_to": datetime(2026, 1, 1, 0, 0, 1, tzinfo=UTC),
        },
        negative={
            "valid_from": datetime(2026, 1, 1, tzinfo=UTC),
            "valid_to": datetime(2026, 1, 1, tzinfo=UTC),
        },
    ),
    "ck_user_targets_adaptive_offset_range": CheckCase(
        table="user_targets",
        positive={"adaptive_offset_kcal": -500},
        negative={"adaptive_offset_kcal": 501},
    ),
    "ck_user_targets_values_positive": CheckCase(
        table="user_targets",
        positive={"bmr_kcal": 0.001},
        negative={"bmr_kcal": 0},
    ),
    "ck_refresh_tokens_expires_after_issued": CheckCase(
        table="refresh_tokens",
        positive={
            "issued_at": datetime(2026, 1, 1, tzinfo=UTC),
            "expires_at": datetime(2026, 1, 1, 0, 0, 1, tzinfo=UTC),
        },
        negative=_issued_and_expired_equal,
    ),
    "ck_water_logs_amount_range": CheckCase(
        table="water_logs",
        positive={"amount_ml": 1},
        negative={"amount_ml": 0},
    ),
    "ck_weight_logs_external_id_for_device": CheckCase(
        table="weight_logs",
        positive={"source": "HEALTH_CONNECT", "external_id": "hc-1"},
        negative={"source": "MANUAL", "external_id": "hc-1"},
    ),
    "ck_health_readings_systolic_range": CheckCase(
        table="health_readings",
        positive={"systolic": 260},
        negative={"systolic": 261},
    ),
    "ck_health_readings_diastolic_range": CheckCase(
        table="health_readings",
        positive={"diastolic": 30},
        negative={"diastolic": 29},
    ),
    "ck_health_readings_pulse_range": CheckCase(
        table="health_readings",
        positive={"pulse": 220},
        negative={"pulse": 221},
    ),
    "ck_health_readings_glucose_range": CheckCase(
        table="health_readings",
        positive={"kind": "GLUCOSE", "glucose_mgdl": 20},
        negative={"kind": "GLUCOSE", "glucose_mgdl": 19},
    ),
    "ck_health_readings_blood_pressure_fields": CheckCase(
        table="health_readings",
        positive={"systolic": 81, "diastolic": 80},
        negative={"systolic": 80, "diastolic": 80},
    ),
    "ck_health_readings_glucose_fields": CheckCase(
        table="health_readings",
        positive={"kind": "GLUCOSE", "pulse": None},
        negative={"kind": "GLUCOSE", "pulse": 70},
    ),
    "ck_health_readings_external_id_for_device": CheckCase(
        table="health_readings",
        positive={"source": "HEALTH_CONNECT", "external_id": "hc-1"},
        negative={"source": "MANUAL", "external_id": "hc-1"},
    ),
    # Replaces the generated case: an OPEN_FOOD_FACTS row cannot have the owner the
    # invalid-value row needs, so the accepted boundary is LABEL_SCAN.
    "ck_product_cache_source_valid": CheckCase(
        table="product_cache",
        positive=_label_scan,
        negative=lambda conn: _label_scan(conn, source=ENUM_INVALID),
    ),
    "ck_product_cache_barcode_digits": CheckCase(
        table="product_cache",
        positive={"barcode": "12345678"},
        negative={"barcode": "1234567"},
    ),
    "ck_product_cache_owner_matches_source": CheckCase(
        table="product_cache",
        positive=_label_scan,
        negative={"source": "LABEL_SCAN", "owner_user_id": None},
    ),
    "ck_product_cache_nutriscore_valid": CheckCase(
        table="product_cache",
        positive={"nutriscore": "E"},
        negative={"nutriscore": "F"},
    ),
    "ck_product_cache_serving_positive": CheckCase(
        table="product_cache",
        positive={"serving_g": 0.001},
        negative={"serving_g": 0},
    ),
    "ck_ai_usage_counts_non_negative": CheckCase(
        table="ai_usage",
        positive={"chat_count": 0, "vision_count": 0},
        negative={"vision_count": -1},
    ),
    "ck_ai_usage_global_counts_non_negative": CheckCase(
        table="ai_usage_global",
        positive={"chat_count": 0, "vision_count": 0},
        negative={"chat_count": -1},
    ),
    "ck_daily_activity_steps_non_negative": CheckCase(
        table="daily_activity",
        positive={"steps": 0},
        negative={"steps": -1},
    ),
    "ck_daily_activity_sleep_minutes_range": CheckCase(
        table="daily_activity",
        positive={"sleep_minutes": 1440},
        negative={"sleep_minutes": 1441},
    ),
    "ck_daily_activity_resting_hr_range": CheckCase(
        table="daily_activity",
        positive={"resting_hr": 20},
        negative={"resting_hr": 19},
    ),
    "ck_consumption_log_items_grams_positive": CheckCase(
        table="consumption_log_items",
        positive={"grams": 0.001},
        negative={"grams": 0},
    ),
    "ck_consumption_log_items_one_source": CheckCase(
        table="consumption_log_items",
        positive={"ingredient_id": None, "product_barcode": "3017620422003"},
        negative={"ingredient_id": None, "product_barcode": None},
    ),
    "ck_assistant_feedback_rating_valid": CheckCase(
        table="assistant_feedback",
        positive={"rating": "down"},
        negative={"rating": "maybe"},
    ),
    "ck_assistant_feedback_message_id_length": CheckCase(
        table="assistant_feedback",
        positive={"message_id": "m"},
        negative={"message_id": ""},
    ),
    "ck_user_lessons_lesson_id_format": CheckCase(
        table="user_lessons",
        positive={"lesson_id": "htn_hidden_salt"},
        negative={"lesson_id": "Hidden Salt"},
    ),
    "ck_user_lessons_quiz_after_completion": CheckCase(
        table="user_lessons",
        positive={"quiz_correct": True, "completed_at": "2026-01-01T10:00:00+00:00"},
        negative={"quiz_correct": True, "completed_at": None},
    ),
    "ck_consumption_log_items_label_not_blank": CheckCase(
        table="consumption_log_items",
        positive={"label": "rice"},
        negative={"label": "  "},
    ),
}


@dataclass(frozen=True)
class UniqueCase:
    table: str
    duplicate: Overrides
    nullable: tuple[str, ...] = ()
    nullable_equal: Overrides = field(default_factory=dict)


def _limit_pair(conn: Connection) -> dict[str, Any]:
    return {
        "condition_id": make_health_condition(conn),
        "nutrient_id": make_nutrient(conn),
        "limit_basis": "ABSOLUTE",
    }


def _restriction_pair(conn: Connection) -> dict[str, Any]:
    return {"condition_id": make_health_condition(conn), "tag_id": make_dietary_tag(conn)}


def _user_condition_pair(conn: Connection) -> dict[str, Any]:
    return {"user_id": make_user(conn), "condition_id": make_health_condition(conn)}


def _weight_day(conn: Connection) -> dict[str, Any]:
    return {"user_id": make_user(conn), "measured_on": date(2026, 6, 1)}


UNIQUE_CASES: dict[str, UniqueCase] = {
    "uq_categories_name_en": UniqueCase("categories", {"name_en": "dup-category"}),
    "uq_cuisines_code": UniqueCase("cuisines", {"code": "DUP_CUISINE"}),
    "uq_allergens_code": UniqueCase("allergens", {"code": "DUP_ALLERGEN"}),
    "uq_dietary_tags_code": UniqueCase("dietary_tags", {"code": "DUP_TAG"}),
    "uq_health_conditions_code": UniqueCase("health_conditions", {"code": "DUP_COND"}),
    "uq_condition_nutrient_limits_condition_nutrient_basis": UniqueCase(
        "condition_nutrient_limits", _limit_pair
    ),
    "uq_condition_tag_restrictions_condition_id_tag_id": UniqueCase(
        "condition_tag_restrictions", _restriction_pair
    ),
    "uq_foods_external_source_external_code": UniqueCase(
        "foods", {"external_source": "MANUAL", "external_code": "DUP_EXT"}
    ),
    "uq_foods_fdc_id": UniqueCase("foods", {"fdc_id": 424242}, nullable=("fdc_id",)),
    "uq_nutrients_code": UniqueCase("nutrients", {"code": "DUP_NUT"}),
    "uq_ingredients_code": UniqueCase("ingredients", {"code": "DUP_ING"}),
    "uq_ingredient_aliases_alias_text_lang": UniqueCase(
        "ingredient_aliases", {"alias_text": "dup-alias", "lang": "en"}
    ),
    "uq_meals_source_ref_external": UniqueCase(
        "meals",
        {"source": "team", "ref_external": "r1"},
        nullable=("ref_external",),
        nullable_equal={"source": "team-nulls"},
    ),
    "uq_users_email": UniqueCase("users", {"email": "dup@example.com"}),
    "uq_user_health_conditions_user_id_condition_id": UniqueCase(
        "user_health_conditions", _user_condition_pair
    ),
    "uq_user_interactions_client_uuid": UniqueCase(
        "user_interactions", lambda _conn: {"client_uuid": uuid4()}, nullable=("client_uuid",)
    ),
    "uq_weight_logs_user_id_measured_on": UniqueCase("weight_logs", _weight_day),
    "uq_refresh_tokens_token_hash": UniqueCase("refresh_tokens", {"token_hash": "dup-hash"}),
    "uq_consumption_logs_client_uuid": UniqueCase(
        "consumption_logs", lambda _conn: {"client_uuid": uuid4()}, nullable=("client_uuid",)
    ),
    "uq_water_logs_client_uuid": UniqueCase(
        "water_logs", lambda _conn: {"client_uuid": uuid4()}, nullable=("client_uuid",)
    ),
    "uq_health_readings_client_uuid": UniqueCase(
        "health_readings", lambda _conn: {"client_uuid": uuid4()}
    ),
    "uq_health_readings_user_id_source_external_id": UniqueCase(
        "health_readings",
        lambda conn: {
            "user_id": make_user(conn),
            "source": "HEALTH_CONNECT",
            "external_id": "hc-dup",
        },
        nullable=("external_id",),
        nullable_equal=lambda conn: {"user_id": make_user(conn), "source": "MANUAL"},
    ),
    "uq_product_cache_owner_user_id_barcode": UniqueCase(
        "product_cache", lambda conn: _label_scan(conn, barcode="12345670")
    ),
}


@dataclass(frozen=True)
class PartialUniqueCase:
    table: str
    # Rows matching the index WHERE clause: the second identical row is rejected.
    duplicate: Overrides
    # Same key, but rows excluded by the WHERE clause: two identical rows are accepted.
    outside_predicate: Overrides


def _user_open_target(conn: Connection) -> dict[str, Any]:
    return {"user_id": make_user(conn), "valid_to": None}


def _user_closed_target(conn: Connection) -> dict[str, Any]:
    return {
        "user_id": make_user(conn),
        "valid_from": datetime(2026, 1, 1, tzinfo=UTC),
        "valid_to": datetime(2026, 2, 1, tzinfo=UTC),
    }


def _plan_day_slot(slot: str) -> Callable[[Connection], dict[str, Any]]:
    def build(conn: Connection) -> dict[str, Any]:
        return {"plan_id": make_meal_plan(conn), "day_index": 0, "slot": slot}

    return build


PARTIAL_UNIQUE_CASES: dict[str, PartialUniqueCase] = {
    "uq_custom_plan_days_active": PartialUniqueCase(
        "custom_plan_days",
        lambda conn: {"user_id": make_user(conn), "active": True},
        lambda conn: {"user_id": make_user(conn), "active": False},
    ),
    "uq_consumption_logs_custom_item_active": PartialUniqueCase(
        "consumption_logs",
        lambda conn: _custom_log(custom_plan_item_id=make_custom_plan_item(conn)),
        lambda conn: _custom_log(
            custom_plan_item_id=make_custom_plan_item(conn),
            deleted_at=datetime(2026, 3, 2, tzinfo=UTC),
        ),
    ),
    "ix_user_targets_user_id": PartialUniqueCase(
        "user_targets", _user_open_target, _user_closed_target
    ),
    "ix_meal_plan_items_plan_id_day_index_slot": PartialUniqueCase(
        "meal_plan_items", _plan_day_slot("BREAKFAST"), _plan_day_slot("SNACK")
    ),
    "ix_product_cache_barcode": PartialUniqueCase(
        "product_cache",
        {"barcode": "12345670"},
        {"barcode": "12345670", "source": "LABEL_SCAN"},
    ),
}


@dataclass(frozen=True)
class IndexCase:
    table: str
    columns: tuple[str, ...]
    method: str = "btree"
    predicate: str | None = None


# Non-unique indexes other than the single-column FK indexes (those are covered by the
# FK-index check). A new secondary index without an entry here fails the suite.
SECONDARY_INDEX_CASES: dict[str, IndexCase] = {
    "ix_ingredient_aliases_alias_normalized": IndexCase(
        "ingredient_aliases", ("alias_normalized",), method="gin"
    ),
    "ix_meals_name_normalized": IndexCase("meals", ("name_normalized",), method="gin"),
    "ix_meals_variant_group": IndexCase("meals", ("variant_group",)),
    "ix_meal_translations_name_normalized": IndexCase(
        "meal_translations", ("name_normalized",), method="gin"
    ),
    "ix_user_interactions_user_id_created_at": IndexCase(
        "user_interactions", ("user_id", "created_at")
    ),
    "ix_meal_plans_user_id_date_from": IndexCase("meal_plans", ("user_id", "date_from")),
    "ix_consumption_logs_user_id_log_date": IndexCase(
        "consumption_logs", ("user_id", "log_date"), predicate="(deleted_at IS NULL)"
    ),
    "ix_consumption_logs_entry_group": IndexCase("consumption_logs", ("entry_group",)),
    "ix_water_logs_user_id_log_date": IndexCase(
        "water_logs", ("user_id", "log_date"), predicate="(deleted_at IS NULL)"
    ),
    "ix_user_targets_user_id_valid_from": IndexCase("user_targets", ("user_id", "valid_from")),
    "ix_refresh_tokens_family_id": IndexCase("refresh_tokens", ("family_id",)),
    "ix_health_readings_user_id_measured_at": IndexCase(
        "health_readings", ("user_id", "measured_at")
    ),
}
