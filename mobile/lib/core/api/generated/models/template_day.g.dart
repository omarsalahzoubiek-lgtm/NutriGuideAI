// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateDay _$TemplateDayFromJson(Map<String, dynamic> json) => TemplateDay(
  items: (json['items'] as List<dynamic>)
      .map((e) => PlannedMeal.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$TemplateDayToJson(TemplateDay instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
