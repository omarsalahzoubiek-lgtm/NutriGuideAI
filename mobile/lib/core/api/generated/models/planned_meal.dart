// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'custom_meal_input.dart';
import 'meal_slot.dart';

part 'planned_meal.g.dart';

@JsonSerializable()
class PlannedMeal {
  const PlannedMeal({
    required this.meal,
    required this.slot,
    this.servings = 1,
    this.clockTime,
  });
  
  factory PlannedMeal.fromJson(Map<String, Object?> json) => _$PlannedMealFromJson(json);
  
  @JsonKey(name: 'clock_time')
  final String? clockTime;
  final CustomMealInput meal;
  final num servings;
  final MealSlot slot;

  Map<String, Object?> toJson() => _$PlannedMealToJson(this);
}
