// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'custom_meal_input.dart';
import 'meal_slot.dart';

part 'custom_meal_log_input.g.dart';

@JsonSerializable()
class CustomMealLogInput {
  const CustomMealLogInput({
    required this.clientUuid,
    required this.consumedAt,
    this.servings = 1,
    this.customMealId,
    this.customPlanItemId,
    this.meal,
    this.slot,
  });
  
  factory CustomMealLogInput.fromJson(Map<String, Object?> json) => _$CustomMealLogInputFromJson(json);
  
  @JsonKey(name: 'client_uuid')
  final String clientUuid;
  @JsonKey(name: 'consumed_at')
  final DateTime consumedAt;
  @JsonKey(name: 'custom_meal_id')
  final int? customMealId;
  @JsonKey(name: 'custom_plan_item_id')
  final int? customPlanItemId;
  final CustomMealInput? meal;
  final num servings;
  final MealSlot? slot;

  Map<String, Object?> toJson() => _$CustomMealLogInputToJson(this);
}
