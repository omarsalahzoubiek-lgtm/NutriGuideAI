// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'custom_ingredient.dart';
import 'custom_meal_out_mode.dart';
import 'manual_nutrients.dart';

part 'custom_meal_out.g.dart';

@JsonSerializable()
class CustomMealOut {
  const CustomMealOut({
    required this.id,
    required this.mode,
    required this.name,
    this.items,
    this.nutrients,
  });
  
  factory CustomMealOut.fromJson(Map<String, Object?> json) => _$CustomMealOutFromJson(json);
  
  final int id;
  final List<CustomIngredient>? items;
  final CustomMealOutMode mode;
  final String name;
  final ManualNutrients? nutrients;

  Map<String, Object?> toJson() => _$CustomMealOutToJson(this);
}
