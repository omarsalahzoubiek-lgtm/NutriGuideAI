// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'custom_meal_input.dart';
import 'meal_slot.dart';
import 'nutrient_totals.dart';

part 'planned_meal_out.g.dart';

@JsonSerializable()
class PlannedMealOut {
  const PlannedMealOut({
    required this.id,
    required this.meal,
    required this.nutrients,
    required this.slot,
    this.servings = 1,
    this.clockTime,
    this.consumedServings,
    this.logId,
  });
  
  factory PlannedMealOut.fromJson(Map<String, Object?> json) => _$PlannedMealOutFromJson(json);
  
  @JsonKey(name: 'clock_time')
  final String? clockTime;
  @JsonKey(name: 'consumed_servings')
  final num? consumedServings;
  final int id;
  @JsonKey(name: 'log_id')
  final int? logId;
  final CustomMealInput meal;
  final NutrientTotals nutrients;
  final num servings;
  final MealSlot slot;

  Map<String, Object?> toJson() => _$PlannedMealOutToJson(this);
}
