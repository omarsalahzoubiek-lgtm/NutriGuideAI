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

  /// Create Custom Meal Log.
  ///
  /// Log a private meal using a stable client UUID.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, RATE_LIMITED, PROFILE_NOT_FOUND, CLOCK_SKEW, CLIENT_UUID_CONFLICT, PLAN_ITEM_NOT_FOUND, PLAN_ITEM_ALREADY_LOGGED, CUSTOM_MEAL_NOT_FOUND, INGREDIENT_NOT_FOUND.
  @POST('/api/v1/custom-meal-logs')
  Future<ConsumptionLogOut> createCustomMealLog({
    @Body() required CustomMealLogInput body,
  });

  /// List Custom Meals.
  ///
  /// List saved recipes for the authenticated user.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR.
  @GET('/api/v1/custom-meals')
  Future<List<CustomMealOut>> listCustomMeals({
    @Query('limit') int? limit = 50,
    @Query('offset') int? offset = 0,
  });

  /// Create Custom Meal.
  ///
  /// Save a private recipe without recording consumption.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR.
  @POST('/api/v1/custom-meals')
  Future<CustomMealOut> createCustomMeal({
    @Body() required CustomMealInput body,
  });

  /// Preview Custom Meal.
  ///
  /// Preview one serving. Unknown nutrient values remain null.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, INGREDIENT_NOT_FOUND, RATE_LIMITED.
  @POST('/api/v1/custom-meals/preview')
  Future<CustomMealPreview> previewCustomMeal({
    @Body() required CustomMealInput body,
  });

  /// Delete Custom Meal.
  ///
  /// Remove a saved recipe. Past logs retain their snapshots.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, CUSTOM_MEAL_NOT_FOUND.
  @DELETE('/api/v1/custom-meals/{meal_id}')
  Future<void> deleteCustomMeal({
    @Path('meal_id') required int mealId,
  });

  /// Update Custom Meal.
  ///
  /// Replace a saved recipe without rewriting earlier logs.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, CUSTOM_MEAL_NOT_FOUND.
  @PUT('/api/v1/custom-meals/{meal_id}')
  Future<CustomMealOut> updateCustomMeal({
    @Path('meal_id') required int mealId,
    @Body() required CustomMealInput body,
  });
}
