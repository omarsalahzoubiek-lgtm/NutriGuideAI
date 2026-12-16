// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/activation.dart';
import '../models/custom_day_out.dart';
import '../models/custom_plan_input.dart';
import '../models/custom_plan_out.dart';
import '../models/day_meal_change.dart';
import '../models/plan_warnings.dart';
import '../models/return_to_system.dart';

part 'custom_plans_client.g.dart';

@RestApi()
abstract class CustomPlansClient {
  factory CustomPlansClient(Dio dio, {String? baseUrl}) = _CustomPlansClient;

  /// Get Custom Plan Day.
  ///
  /// Return the active private plan for this day, or null.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR.
  @GET('/api/v1/custom-plan-days/{day}')
  Future<CustomDayOut?> getCustomPlanDay({
    @Path('day') required DateTime day,
  });

  /// Change Custom Plan Day.
  ///
  /// Add or replace an unlogged item on the selected private day.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, CUSTOM_PLAN_NOT_FOUND, CUSTOM_PLAN_WARNINGS, CUSTOM_PLAN_CONFLICT, PROFILE_NOT_FOUND, INGREDIENT_NOT_FOUND.
  @POST('/api/v1/custom-plan-days/{day}/meals')
  Future<CustomDayOut> changeCustomPlanDay({
    @Path('day') required DateTime day,
    @Body() required DayMealChange body,
  });

  /// List Custom Plans.
  ///
  /// List private plan templates, newest first.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR.
  @GET('/api/v1/custom-plans')
  Future<List<CustomPlanOut>> listCustomPlans({
    @Query('limit') int? limit = 50,
  });

  /// Create Custom Plan.
  ///
  /// Save a plan template without activating it.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, INGREDIENT_NOT_FOUND.
  @POST('/api/v1/custom-plans')
  Future<CustomPlanOut> createCustomPlan({
    @Body() required CustomPlanInput body,
  });

  /// Restore System Plan.
  ///
  /// Deactivate private plans from the selected local day onwards.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, CUSTOM_PLAN_CONFLICT, PROFILE_NOT_FOUND.
  @POST('/api/v1/custom-plans/return-to-system')
  Future<void> restoreSystemPlan({
    @Body() required ReturnToSystem body,
  });

  /// Preview Custom Plan Warnings.
  ///
  /// Check a template for warnings without changing assignments.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, PROFILE_NOT_FOUND, INGREDIENT_NOT_FOUND.
  @POST('/api/v1/custom-plans/warnings')
  Future<PlanWarnings> previewCustomPlanWarnings({
    @Body() required CustomPlanInput body,
  });

  /// Update Custom Plan.
  ///
  /// Replace a private template without changing assigned days.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, CUSTOM_PLAN_NOT_FOUND, INGREDIENT_NOT_FOUND.
  @PUT('/api/v1/custom-plans/{plan_id}')
  Future<CustomPlanOut> updateCustomPlan({
    @Path('plan_id') required int planId,
    @Body() required CustomPlanInput body,
  });

  /// Activate Custom Plan.
  ///
  /// Assign the template to local dates. Review warning reasons before acknowledging.
  /// Error codes: UNAUTHORIZED, VALIDATION_ERROR, CUSTOM_PLAN_NOT_FOUND, CUSTOM_PLAN_WARNINGS, CUSTOM_PLAN_CONFLICT, PROFILE_NOT_FOUND, INGREDIENT_NOT_FOUND.
  @POST('/api/v1/custom-plans/{plan_id}/activate')
  Future<List<CustomDayOut>> activateCustomPlan({
    @Path('plan_id') required int planId,
    @Body() required Activation body,
  });
}
