// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'custom_plan_out_source.dart';
import 'template_day.dart';

part 'custom_plan_out.g.dart';

@JsonSerializable()
class CustomPlanOut {
  const CustomPlanOut({
    required this.days,
    required this.id,
    required this.name,
    required this.source,
    this.targetKcal,
  });
  
  factory CustomPlanOut.fromJson(Map<String, Object?> json) => _$CustomPlanOutFromJson(json);
  
  final List<TemplateDay> days;
  final int id;
  final String name;
  final CustomPlanOutSource source;
  @JsonKey(name: 'target_kcal')
  final num? targetKcal;

  Map<String, Object?> toJson() => _$CustomPlanOutToJson(this);
}
