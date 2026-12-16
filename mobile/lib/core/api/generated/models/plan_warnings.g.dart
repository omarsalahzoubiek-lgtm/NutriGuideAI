// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_warnings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanWarnings _$PlanWarningsFromJson(Map<String, dynamic> json) => PlanWarnings(
  warnings: (json['warnings'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$PlanWarningsToJson(PlanWarnings instance) =>
    <String, dynamic>{'warnings': instance.warnings};
