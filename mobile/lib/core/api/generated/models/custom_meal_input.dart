// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'custom_ingredient.dart';
import 'custom_meal_input_mode.dart';
import 'manual_nutrients.dart';

part 'custom_meal_input.g.dart';

@JsonSerializable()
class CustomMealInput {
  const CustomMealInput({
    required this.mode,
    required this.name,
    this.items,
    this.nutrients,
  });
  
  factory CustomMealInput.fromJson(Map<String, Object?> json) => _$CustomMealInputFromJson(json);
  
  final List<CustomIngredient>? items;
  final CustomMealInputMode mode;
  final String name;
  final ManualNutrients? nutrients;

  Map<String, Object?> toJson() => _$CustomMealInputToJson(this);
}
