// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'planned_meal.dart';

part 'template_day.g.dart';

@JsonSerializable()
class TemplateDay {
  const TemplateDay({
    required this.items,
  });
  
  factory TemplateDay.fromJson(Map<String, Object?> json) => _$TemplateDayFromJson(json);
  
  final List<PlannedMeal> items;

  Map<String, Object?> toJson() => _$TemplateDayToJson(this);
}
