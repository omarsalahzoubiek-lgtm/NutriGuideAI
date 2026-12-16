// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'custom_day_out_source.dart';
import 'nutrient_totals.dart';
import 'planned_meal_out.dart';

part 'custom_day_out.g.dart';

@JsonSerializable()
class CustomDayOut {
  const CustomDayOut({
    required this.completed,
    required this.date,
    required this.id,
    required this.items,
    required this.name,
    required this.planId,
    required this.source,
    required this.total,
    required this.totals,
    this.targetKcal,
  });
  
  factory CustomDayOut.fromJson(Map<String, Object?> json) => _$CustomDayOutFromJson(json);
  
  final int completed;
  final DateTime date;
  final int id;
  final List<PlannedMealOut> items;
  final String name;
  @JsonKey(name: 'plan_id')
  final int planId;
  final CustomDayOutSource source;
  @JsonKey(name: 'target_kcal')
  final num? targetKcal;
  final int total;
  final NutrientTotals totals;

  Map<String, Object?> toJson() => _$CustomDayOutToJson(this);
}
