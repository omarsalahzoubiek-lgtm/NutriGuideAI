// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_plan_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomPlanOut _$CustomPlanOutFromJson(Map<String, dynamic> json) =>
    CustomPlanOut(
      days: (json['days'] as List<dynamic>)
          .map((e) => TemplateDay.fromJson(e as Map<String, dynamic>))
          .toList(),
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      source: CustomPlanOutSource.fromJson(json['source'] as String),
      targetKcal: json['target_kcal'] as num?,
    );

Map<String, dynamic> _$CustomPlanOutToJson(CustomPlanOut instance) =>
    <String, dynamic>{
      'days': instance.days.map((e) => e.toJson()).toList(),
      'id': instance.id,
      'name': instance.name,
      'source': instance.source.toJson(),
      'target_kcal': instance.targetKcal,
    };
