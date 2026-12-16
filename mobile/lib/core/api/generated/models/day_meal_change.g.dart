// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_meal_change.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DayMealChange _$DayMealChangeFromJson(Map<String, dynamic> json) =>
    DayMealChange(
      item: PlannedMeal.fromJson(json['item'] as Map<String, dynamic>),
      replaceItemId: (json['replace_item_id'] as num?)?.toInt(),
      acknowledgeWarnings: json['acknowledge_warnings'] as bool? ?? false,
    );

Map<String, dynamic> _$DayMealChangeToJson(DayMealChange instance) =>
    <String, dynamic>{
      'acknowledge_warnings': instance.acknowledgeWarnings,
      'item': instance.item.toJson(),
      'replace_item_id': instance.replaceItemId,
    };
