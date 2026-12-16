// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planned_meal_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlannedMealOut _$PlannedMealOutFromJson(Map<String, dynamic> json) =>
    PlannedMealOut(
      id: (json['id'] as num).toInt(),
      meal: CustomMealInput.fromJson(json['meal'] as Map<String, dynamic>),
      nutrients: NutrientTotals.fromJson(
        json['nutrients'] as Map<String, dynamic>,
      ),
      slot: MealSlot.fromJson(json['slot'] as String),
      servings: json['servings'] as num? ?? 1,
      clockTime: json['clock_time'] as String?,
      consumedServings: json['consumed_servings'] as num?,
      logId: (json['log_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PlannedMealOutToJson(PlannedMealOut instance) =>
    <String, dynamic>{
      'clock_time': instance.clockTime,
      'consumed_servings': instance.consumedServings,
      'id': instance.id,
      'log_id': instance.logId,
      'meal': instance.meal.toJson(),
      'nutrients': instance.nutrients.toJson(),
      'servings': instance.servings,
      'slot': instance.slot.toJson(),
    };
