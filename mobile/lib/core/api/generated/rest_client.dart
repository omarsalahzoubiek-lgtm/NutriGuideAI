// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';

import 'clients/adherence_client.dart';
import 'clients/ai_client.dart';
import 'clients/assistant_client.dart';
import 'clients/auth_client.dart';
import 'clients/catalog_client.dart';
import 'clients/consumption_client.dart';
import 'clients/custom_meals_client.dart';
import 'clients/custom_plans_client.dart';
import 'clients/activity_client.dart';
import 'clients/plans_client.dart';
import 'clients/health_client.dart';
import 'clients/health_readings_client.dart';
import 'clients/ingredients_client.dart';
import 'clients/interactions_client.dart';
import 'clients/lessons_client.dart';
import 'clients/account_client.dart';
import 'clients/meal_prefs_client.dart';
import 'clients/profile_client.dart';
import 'clients/meals_client.dart';
import 'clients/products_client.dart';
import 'clients/reference_client.dart';
import 'clients/sync_client.dart';
import 'clients/vision_client.dart';
import 'clients/water_client.dart';
import 'clients/weights_client.dart';

/// NutriGuideAI API `v1.3.0`
class RestClient {
  RestClient(
    Dio dio, {
    String? baseUrl,
  })  : _dio = dio,
        _baseUrl = baseUrl;

  final Dio _dio;
  final String? _baseUrl;

  static String get version => '1.3.0';

  AdherenceClient? _adherence;
  AiClient? _ai;
  AssistantClient? _assistant;
  AuthClient? _auth;
  CatalogClient? _catalog;
  ConsumptionClient? _consumption;
  CustomMealsClient? _customMeals;
  CustomPlansClient? _customPlans;
  ActivityClient? _activity;
  PlansClient? _plans;
  HealthClient? _health;
  HealthReadingsClient? _healthReadings;
  IngredientsClient? _ingredients;
  InteractionsClient? _interactions;
  LessonsClient? _lessons;
  AccountClient? _account;
  MealPrefsClient? _mealPrefs;
  ProfileClient? _profile;
  MealsClient? _meals;
  ProductsClient? _products;
  ReferenceClient? _reference;
  SyncClient? _sync;
  VisionClient? _vision;
  WaterClient? _water;
  WeightsClient? _weights;

  AdherenceClient get adherence => _adherence ??= AdherenceClient(_dio, baseUrl: _baseUrl);

  AiClient get ai => _ai ??= AiClient(_dio, baseUrl: _baseUrl);

  AssistantClient get assistant => _assistant ??= AssistantClient(_dio, baseUrl: _baseUrl);

  AuthClient get auth => _auth ??= AuthClient(_dio, baseUrl: _baseUrl);

  CatalogClient get catalog => _catalog ??= CatalogClient(_dio, baseUrl: _baseUrl);

  ConsumptionClient get consumption => _consumption ??= ConsumptionClient(_dio, baseUrl: _baseUrl);

  CustomMealsClient get customMeals => _customMeals ??= CustomMealsClient(_dio, baseUrl: _baseUrl);

  CustomPlansClient get customPlans => _customPlans ??= CustomPlansClient(_dio, baseUrl: _baseUrl);

  ActivityClient get activity => _activity ??= ActivityClient(_dio, baseUrl: _baseUrl);

  PlansClient get plans => _plans ??= PlansClient(_dio, baseUrl: _baseUrl);

  HealthClient get health => _health ??= HealthClient(_dio, baseUrl: _baseUrl);

  HealthReadingsClient get healthReadings => _healthReadings ??= HealthReadingsClient(_dio, baseUrl: _baseUrl);

  IngredientsClient get ingredients => _ingredients ??= IngredientsClient(_dio, baseUrl: _baseUrl);

  InteractionsClient get interactions => _interactions ??= InteractionsClient(_dio, baseUrl: _baseUrl);

  LessonsClient get lessons => _lessons ??= LessonsClient(_dio, baseUrl: _baseUrl);

  AccountClient get account => _account ??= AccountClient(_dio, baseUrl: _baseUrl);

  MealPrefsClient get mealPrefs => _mealPrefs ??= MealPrefsClient(_dio, baseUrl: _baseUrl);

  ProfileClient get profile => _profile ??= ProfileClient(_dio, baseUrl: _baseUrl);

  MealsClient get meals => _meals ??= MealsClient(_dio, baseUrl: _baseUrl);

  ProductsClient get products => _products ??= ProductsClient(_dio, baseUrl: _baseUrl);

  ReferenceClient get reference => _reference ??= ReferenceClient(_dio, baseUrl: _baseUrl);

  SyncClient get sync => _sync ??= SyncClient(_dio, baseUrl: _baseUrl);

  VisionClient get vision => _vision ??= VisionClient(_dio, baseUrl: _baseUrl);

  WaterClient get water => _water ??= WaterClient(_dio, baseUrl: _baseUrl);

  WeightsClient get weights => _weights ??= WeightsClient(_dio, baseUrl: _baseUrl);
}
