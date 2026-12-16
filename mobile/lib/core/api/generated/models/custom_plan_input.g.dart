// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_plan_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomPlanInput _$CustomPlanInputFromJson(Map<String, dynamic> json) =>
    CustomPlanInput(
      days: (json['days'] as List<dynamic>)
          .map((e) => TemplateDay.fromJson(e as Map<String, dynamic>))
          .toList(),
      name: json['name'] as String,
      source: CustomPlanInputSource.fromJson(json['source'] as String),
      targetKcal: json['target_kcal'] as num?,
    );

Map<String, dynamic> _$CustomPlanInputToJson(CustomPlanInput instance) =>
    <String, dynamic>{
      'days': instance.days.map((e) => e.toJson()).toList(),
      'name': instance.name,
      'source': instance.source.toJson(),
      'target_kcal': instance.targetKcal,
    };
