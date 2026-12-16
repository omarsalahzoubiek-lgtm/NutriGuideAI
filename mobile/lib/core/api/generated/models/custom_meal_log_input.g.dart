// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_meal_log_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomMealLogInput _$CustomMealLogInputFromJson(Map<String, dynamic> json) =>
    CustomMealLogInput(
      clientUuid: json['client_uuid'] as String,
      consumedAt: DateTime.parse(json['consumed_at'] as String),
      servings: json['servings'] as num? ?? 1,
      customMealId: (json['custom_meal_id'] as num?)?.toInt(),
      customPlanItemId: (json['custom_plan_item_id'] as num?)?.toInt(),
      meal: json['meal'] == null
          ? null
          : CustomMealInput.fromJson(json['meal'] as Map<String, dynamic>),
      slot: json['slot'] == null
          ? null
          : MealSlot.fromJson(json['slot'] as String),
    );

Map<String, dynamic> _$CustomMealLogInputToJson(CustomMealLogInput instance) =>
    <String, dynamic>{
      'client_uuid': instance.clientUuid,
      'consumed_at': instance.consumedAt.toIso8601String(),
      'custom_meal_id': instance.customMealId,
      'custom_plan_item_id': instance.customPlanItemId,
      'meal': instance.meal?.toJson(),
      'servings': instance.servings,
      'slot': instance.slot?.toJson(),
    };
