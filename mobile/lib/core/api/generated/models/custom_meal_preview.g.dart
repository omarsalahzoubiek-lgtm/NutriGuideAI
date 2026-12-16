// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_meal_preview.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomMealPreview _$CustomMealPreviewFromJson(Map<String, dynamic> json) =>
    CustomMealPreview(
      complete: json['complete'] as bool,
      nutrients: NutrientTotals.fromJson(
        json['nutrients'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$CustomMealPreviewToJson(CustomMealPreview instance) =>
    <String, dynamic>{
      'complete': instance.complete,
      'nutrients': instance.nutrients.toJson(),
    };
