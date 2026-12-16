// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

part 'custom_ingredient.g.dart';

@JsonSerializable()
class CustomIngredient {
  const CustomIngredient({
    required this.grams,
    required this.label,
    this.ingredientId,
  });
  
  factory CustomIngredient.fromJson(Map<String, Object?> json) => _$CustomIngredientFromJson(json);
  
  final num grams;
  @JsonKey(name: 'ingredient_id')
  final int? ingredientId;
  final String label;

  Map<String, Object?> toJson() => _$CustomIngredientToJson(this);
}
