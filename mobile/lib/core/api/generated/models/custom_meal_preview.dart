// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:json_annotation/json_annotation.dart';

import 'nutrient_totals.dart';

part 'custom_meal_preview.g.dart';

@JsonSerializable()
class CustomMealPreview {
  const CustomMealPreview({
    required this.complete,
    required this.nutrients,
  });
  
  factory CustomMealPreview.fromJson(Map<String, Object?> json) => _$CustomMealPreviewFromJson(json);
  
  final bool complete;
  final NutrientTotals nutrients;

  Map<String, Object?> toJson() => _$CustomMealPreviewToJson(this);
}
