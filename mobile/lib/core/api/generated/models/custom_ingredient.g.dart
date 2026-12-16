// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_ingredient.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomIngredient _$CustomIngredientFromJson(Map<String, dynamic> json) =>
    CustomIngredient(
      grams: json['grams'] as num,
      label: json['label'] as String,
      ingredientId: (json['ingredient_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CustomIngredientToJson(CustomIngredient instance) =>
    <String, dynamic>{
      'grams': instance.grams,
      'ingredient_id': instance.ingredientId,
      'label': instance.label,
    };
