// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'planned_meal.dart';

part 'day_meal_change.g.dart';

@JsonSerializable()
class DayMealChange {
  const DayMealChange({
    required this.item,
    this.replaceItemId,
    this.acknowledgeWarnings = false,
  });
  
  factory DayMealChange.fromJson(Map<String, Object?> json) => _$DayMealChangeFromJson(json);
  
  @JsonKey(name: 'acknowledge_warnings')
  final bool acknowledgeWarnings;
  final PlannedMeal item;
  @JsonKey(name: 'replace_item_id')
  final int? replaceItemId;

  Map<String, Object?> toJson() => _$DayMealChangeToJson(this);
}
