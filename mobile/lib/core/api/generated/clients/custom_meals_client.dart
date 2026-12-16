// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/consumption_log_out.dart';
import '../models/custom_meal_input.dart';
import '../models/custom_meal_log_input.dart';
import '../models/custom_meal_out.dart';
import '../models/custom_meal_preview.dart';

part 'custom_meals_client.g.dart';

@RestApi()
abstract class CustomMealsClient {
  factory CustomMealsClient(Dio dio, {String? baseUrl}) = _CustomMealsClient;

  /// Create Custom Meal Log
  @POST('/api/v1/custom-meal-logs')
  Future<ConsumptionLogOut> createCustomMealLog({
    @Body() required CustomMealLogInput body,
  });

  /// List Custom Meals
  @GET('/api/v1/custom-meals')
  Future<List<CustomMealOut>> listCustomMeals({
    @Query('limit') int? limit = 50,
    @Query('offset') int? offset = 0,
  });

  /// Create Custom Meal
  @POST('/api/v1/custom-meals')
  Future<CustomMealOut> createCustomMeal({
    @Body() required CustomMealInput body,
  });

  /// Preview Custom Meal
  @POST('/api/v1/custom-meals/preview')
  Future<CustomMealPreview> previewCustomMeal({
    @Body() required CustomMealInput body,
  });

  /// Delete Custom Meal
  @DELETE('/api/v1/custom-meals/{meal_id}')
  Future<void> deleteCustomMeal({
    @Path('meal_id') required int mealId,
  });

  /// Update Custom Meal
  @PUT('/api/v1/custom-meals/{meal_id}')
  Future<CustomMealOut> updateCustomMeal({
    @Path('meal_id') required int mealId,
    @Body() required CustomMealInput body,
  });
}
