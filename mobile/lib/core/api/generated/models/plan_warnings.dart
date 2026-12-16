// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'plan_warnings.g.dart';

@JsonSerializable()
class PlanWarnings {
  const PlanWarnings({
    required this.warnings,
  });
  
  factory PlanWarnings.fromJson(Map<String, Object?> json) => _$PlanWarningsFromJson(json);
  
  final List<String> warnings;

  Map<String, Object?> toJson() => _$PlanWarningsToJson(this);
}
