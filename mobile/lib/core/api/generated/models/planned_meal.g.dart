// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planned_meal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlannedMeal _$PlannedMealFromJson(Map<String, dynamic> json) => PlannedMeal(
  meal: CustomMealInput.fromJson(json['meal'] as Map<String, dynamic>),
  slot: MealSlot.fromJson(json['slot'] as String),
  servings: json['servings'] as num? ?? 1,
  clockTime: json['clock_time'] as String?,
);

Map<String, dynamic> _$PlannedMealToJson(PlannedMeal instance) =>
    <String, dynamic>{
      'clock_time': instance.clockTime,
      'meal': instance.meal.toJson(),
      'servings': instance.servings,
      'slot': instance.slot.toJson(),
    };
