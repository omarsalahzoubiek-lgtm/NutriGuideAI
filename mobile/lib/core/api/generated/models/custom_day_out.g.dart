// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_day_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomDayOut _$CustomDayOutFromJson(Map<String, dynamic> json) => CustomDayOut(
  completed: (json['completed'] as num).toInt(),
  date: DateTime.parse(json['date'] as String),
  id: (json['id'] as num).toInt(),
  items: (json['items'] as List<dynamic>)
      .map((e) => PlannedMealOut.fromJson(e as Map<String, dynamic>))
      .toList(),
  name: json['name'] as String,
  planId: (json['plan_id'] as num).toInt(),
  source: CustomDayOutSource.fromJson(json['source'] as String),
  total: (json['total'] as num).toInt(),
  totals: NutrientTotals.fromJson(json['totals'] as Map<String, dynamic>),
  targetKcal: json['target_kcal'] as num?,
);

Map<String, dynamic> _$CustomDayOutToJson(CustomDayOut instance) =>
    <String, dynamic>{
      'completed': instance.completed,
      'date': instance.date.toIso8601String(),
      'id': instance.id,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'name': instance.name,
      'plan_id': instance.planId,
      'source': instance.source.toJson(),
      'target_kcal': instance.targetKcal,
      'total': instance.total,
      'totals': instance.totals.toJson(),
    };
