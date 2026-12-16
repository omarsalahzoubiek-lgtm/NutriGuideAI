// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_meal_out.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomMealOut _$CustomMealOutFromJson(Map<String, dynamic> json) =>
    CustomMealOut(
      id: (json['id'] as num).toInt(),
      mode: CustomMealOutMode.fromJson(json['mode'] as String),
      name: json['name'] as String,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => CustomIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      nutrients: json['nutrients'] == null
          ? null
          : ManualNutrients.fromJson(json['nutrients'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomMealOutToJson(CustomMealOut instance) =>
    <String, dynamic>{
      'id': instance.id,
      'items': instance.items?.map((e) => e.toJson()).toList(),
      'mode': instance.mode.toJson(),
      'name': instance.name,
      'nutrients': instance.nutrients?.toJson(),
    };
