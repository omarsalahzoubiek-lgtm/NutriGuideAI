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

  /// Get Custom Plan Day
  @GET('/api/v1/custom-plan-days/{day}')
  Future<CustomDayOut?> getCustomPlanDay({
    @Path('day') required DateTime day,
  });

  /// Change Custom Plan Day
  @POST('/api/v1/custom-plan-days/{day}/meals')
  Future<CustomDayOut> changeCustomPlanDay({
    @Path('day') required DateTime day,
    @Body() required DayMealChange body,
  });

  /// List Custom Plans
  @GET('/api/v1/custom-plans')
  Future<List<CustomPlanOut>> listCustomPlans({
    @Query('limit') int? limit = 50,
  });

  /// Create Custom Plan
  @POST('/api/v1/custom-plans')
  Future<CustomPlanOut> createCustomPlan({
    @Body() required CustomPlanInput body,
  });

  /// Restore System Plan
  @POST('/api/v1/custom-plans/return-to-system')
  Future<void> restoreSystemPlan({
    @Body() required ReturnToSystem body,
  });

  /// Preview Custom Plan Warnings
  @POST('/api/v1/custom-plans/warnings')
  Future<PlanWarnings> previewCustomPlanWarnings({
    @Body() required CustomPlanInput body,
  });

  /// Update Custom Plan
  @PUT('/api/v1/custom-plans/{plan_id}')
  Future<CustomPlanOut> updateCustomPlan({
    @Path('plan_id') required int planId,
    @Body() required CustomPlanInput body,
  });

  /// Activate Custom Plan
  @POST('/api/v1/custom-plans/{plan_id}/activate')
  Future<List<CustomDayOut>> activateCustomPlan({
    @Path('plan_id') required int planId,
    @Body() required Activation body,
  });
}
