// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_meal_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomMealInput _$CustomMealInputFromJson(Map<String, dynamic> json) =>
    CustomMealInput(
      mode: CustomMealInputMode.fromJson(json['mode'] as String),
      name: json['name'] as String,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => CustomIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      nutrients: json['nutrients'] == null
          ? null
          : ManualNutrients.fromJson(json['nutrients'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CustomMealInputToJson(CustomMealInput instance) =>
    <String, dynamic>{
      'items': instance.items?.map((e) => e.toJson()).toList(),
      'mode': instance.mode.toJson(),
      'name': instance.name,
      'nutrients': instance.nutrients?.toJson(),
    };
