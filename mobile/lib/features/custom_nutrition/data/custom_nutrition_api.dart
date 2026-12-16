import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/personal_data.dart';
import '../../../core/network/dio_provider.dart';
import '../../logging/data/logging_providers.dart';
import '../../plan/data/plan_providers.dart';

typedef Json = Map<String, dynamic>;

Json jsonObject(Object? value) => Map<String, dynamic>.from(value as Map);

class CustomNutritionApi {
  CustomNutritionApi(this._dio);
  final Dio _dio;

  Future<Json?> day(String date) async {
    final result = await _dio.get<Object?>('/api/v1/custom-plan-days/$date');
    return result.data == null ? null : jsonObject(result.data);
  }

  Future<List<Json>> plans() async {
    final result = await _dio.get<Object?>('/api/v1/custom-plans');
    return (result.data as List).map(jsonObject).toList();
  }

  Future<List<Json>> meals() async {
    final result = await _dio.get<Object?>('/api/v1/custom-meals');
    return (result.data as List).map(jsonObject).toList();
  }

  Future<List<Json>> ingredients(String query) async {
    final response = await _dio.get<Object?>(
      '/api/v1/ingredients',
      queryParameters: {'q': query, 'limit': 8},
    );
    return (jsonObject(response.data)['items'] as List)
        .map(jsonObject)
        .toList();
  }

  Future<Json> preview(Json meal) async {
    final response = await _dio.post<Object?>(
      '/api/v1/custom-meals/preview',
      data: meal,
    );
    return jsonObject(response.data);
  }

  Future<Json> saveMeal(Json meal, {int? id}) async {
    final result = id == null
        ? await _dio.post<Object?>('/api/v1/custom-meals', data: meal)
        : await _dio.put<Object?>('/api/v1/custom-meals/$id', data: meal);
    return jsonObject(result.data);
  }

  Future<void> deleteMeal(int id) async {
    await _dio.delete<Object?>('/api/v1/custom-meals/$id');
  }

  Future<Json> savePlan(Json plan, {int? id}) async {
    final result = id == null
        ? await _dio.post<Object?>('/api/v1/custom-plans', data: plan)
        : await _dio.put<Object?>('/api/v1/custom-plans/$id', data: plan);
    return jsonObject(result.data);
  }

  Future<List<String>> warnings(Json plan) async {
    final result = await _dio.post<Object?>(
      '/api/v1/custom-plans/warnings',
      data: plan,
    );
    return List<String>.from(jsonObject(result.data)['warnings'] as List);
  }

  Future<void> activate(int id, Json activation) async {
    await _dio.post<Object?>(
      '/api/v1/custom-plans/$id/activate',
      data: activation,
    );
  }

  Future<void> returnToSystem(String date) async {
    await _dio.post<Object?>(
      '/api/v1/custom-plans/return-to-system',
      data: {'start_date': date},
    );
  }

  Future<void> changeDay(String date, Json change) async {
    await _dio.post<Object?>(
      '/api/v1/custom-plan-days/$date/meals',
      data: change,
    );
  }

  Future<void> eat(
    int itemId,
    double servings,
    String uuid,
    DateTime at,
  ) async {
    await _dio.post<Object?>(
      '/api/v1/custom-meal-logs',
      data: {
        'client_uuid': uuid,
        'consumed_at': at.toUtc().toIso8601String(),
        'custom_plan_item_id': itemId,
        'servings': servings,
      },
    );
  }

  Future<void> correct(int logId, double servings, String uuid) async {
    await _dio.post<Object?>(
      '/api/v1/consumption-logs/$logId/correction',
      data: {'new_client_uuid': uuid, 'servings_consumed': servings},
    );
  }

  Future<void> undo(int logId) async {
    await _dio.delete<Object?>('/api/v1/consumption-logs/$logId');
  }

  Future<String> imageDraft(Uint8List bytes, String mime) async {
    final result = await _dio.post<Object?>(
      '/api/v1/vision/custom-plan',
      data: FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: 'schedule',
          contentType: DioMediaType.parse(mime),
        ),
      }),
      options: Options(receiveTimeout: const Duration(seconds: 60)),
    );
    return jsonObject(result.data)['text'] as String;
  }
}

String customOperationId() => const Uuid().v4();

/// Keep the original structured warning codes for review.
List<String> customWarningCodes(Object error) {
  if (error is DioException && error.response?.data is Map) {
    final body = jsonObject(error.response?.data);
    if (body['code'] == 'CUSTOM_PLAN_WARNINGS' && body['reasons'] is List) {
      return List<String>.from(body['reasons'] as List);
    }
  }
  return const [];
}

final customNutritionApiProvider = Provider<CustomNutritionApi>((ref) {
  return CustomNutritionApi(ref.watch(dioProvider));
});

final customDayProvider = FutureProvider.autoDispose.family<Json?, String>((
  ref,
  date,
) {
  ref.watch(planOfflineProvider);
  ref.watch(outboxCountsProvider);
  final api = ref.watch(customNutritionApiProvider);
  final personal = ref.watch(personalDataStoreProvider);
  return _cachedDay(api, personal, date);
});

Future<Json?> _cachedDay(
  CustomNutritionApi api,
  PersonalDataStore personal,
  String date,
) async {
  final seen = personal.generation;
  final prefs = await SharedPreferences.getInstance();
  final owner = prefs.getString(accountOwnerPreferenceKey);
  final key = 'ng.custom.day.$owner.$date';
  bool sameAccount() =>
      owner != null &&
      seen == personal.generation &&
      prefs.getString(accountOwnerPreferenceKey) == owner;
  try {
    final day = await api.day(date);
    if (sameAccount()) {
      if (day == null) {
        await prefs.remove(key);
      } else {
        await prefs.setString(key, jsonEncode(day));
      }
    }
    return seen == personal.generation ? day : null;
  } on DioException catch (e) {
    final offline = [
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
    ].contains(e.type);
    if (!offline || !sameAccount()) rethrow;
    final saved = prefs.getString(key);
    if (saved == null) rethrow;
    return jsonObject(jsonDecode(saved));
  }
}

final customPendingProvider = StreamProvider.autoDispose<Map<int, String>>(
  (ref) => ref.watch(outboxStoreProvider).watchCustomPlanCreates(),
);

bool isPlanConflict(Object error) =>
    error is DioException &&
    error.response?.data is Map &&
    jsonObject(error.response?.data)['code'] == 'CUSTOM_PLAN_CONFLICT';
