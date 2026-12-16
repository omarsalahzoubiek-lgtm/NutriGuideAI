// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'custom_plan_input_source.dart';
import 'template_day.dart';

part 'custom_plan_input.g.dart';

@JsonSerializable()
class CustomPlanInput {
  const CustomPlanInput({
    required this.days,
    required this.name,
    required this.source,
    this.targetKcal,
  });
  
  factory CustomPlanInput.fromJson(Map<String, Object?> json) => _$CustomPlanInputFromJson(json);
  
  final List<TemplateDay> days;
  final String name;
  final CustomPlanInputSource source;
  @JsonKey(name: 'target_kcal')
  final num? targetKcal;

  Map<String, Object?> toJson() => _$CustomPlanInputToJson(this);
}
