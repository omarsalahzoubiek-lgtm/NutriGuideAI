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

/// A single account session. Never let a late response refill a cleared cache.
class _DayCache {
  _DayCache(this.store, this.prefs, this.owner, this.generation);
  final PersonalDataStore store;
  final SharedPreferences prefs;
  final String owner;
  final int generation;
  String get prefix => 'ng.custom.day.$owner.';

  static Future<_DayCache?> open(PersonalDataStore? store) async {
    if (store == null) return null;
    final generation = store.generation;
    final prefs = await SharedPreferences.getInstance();
    final owner = prefs.getString(accountOwnerPreferenceKey);
    if (owner == null || generation != store.generation) return null;
    return _DayCache(store, prefs, owner, generation);
  }

  bool get current =>
      store.generation == generation &&
      prefs.getString(accountOwnerPreferenceKey) == owner;

  Json? read(String date) {
    if (!current) return null;
    final saved = prefs.getString('$prefix$date');
    if (saved == null) return null;
    try {
      final decoded = jsonDecode(saved);
      return decoded is Json && decoded['date'] == date ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> save(String date, Json? day) async {
    if (!current) return;
    final key = '$prefix$date';
    if (day == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, jsonEncode(day));
    }
  }

  Future<void> removeFrom(String start) async {
    for (final key in prefs.getKeys()) {
      if (!current) return;
      if (key.startsWith(prefix) &&
          key.substring(prefix.length).compareTo(start) >= 0) {
        await prefs.remove(key);
      }
    }
  }
}

class CustomNutritionApi {
  CustomNutritionApi(this._dio, [this._personal]);
  final Dio _dio;
  final PersonalDataStore? _personal;
  int _revision = 0;

  Future<Json?> day(String date) async {
    final generation = _personal?.generation;
    final cache = await _DayCache.open(_personal);
    final revision = _revision;
    try {
      final result = await _dio.get<Object?>('/api/v1/custom-plan-days/$date');
      if (generation != _personal?.generation || cache?.current == false) {
        return null;
      }
      // A mutation completed while this older GET was in flight.
      if (revision != _revision) return cache?.read(date);
      final day = result.data == null ? null : jsonObject(result.data);
      try {
        await cache?.save(date, day);
      } on Exception {
        // A cache failure must not hide the server response.
      }
      return generation == _personal?.generation ? day : null;
    } on DioException catch (e) {
      const offline = {
        DioExceptionType.connectionError,
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
      };
      if (!offline.contains(e.type)) rethrow;
      final saved = cache?.read(date);
      if (saved == null) rethrow;
      return saved;
    }
  }

  Future<void> _updateDays(String path, Json body, {String? removeFrom}) async {
    final cache = await _DayCache.open(_personal);
    final result = await _dio.post<Object?>(path, data: body);
    _revision++;
    if (cache == null || !cache.current) return;
    try {
      if (removeFrom != null) {
        await cache.removeFrom(removeFrom);
        return;
      }
      final data = result.data;
      final days = data is List ? data : [data];
      for (final day in days) {
        if (day is Json && day['date'] is String) {
          await cache.save(day['date'] as String, day);
        }
      }
    } on Exception {
      // The server already committed. Do not make the user repeat a write.
    }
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

  Future<void> activate(int id, Json activation) =>
      _updateDays('/api/v1/custom-plans/$id/activate', activation);

  Future<void> returnToSystem(String date) => _updateDays(
    '/api/v1/custom-plans/return-to-system',
    {'start_date': date},
    removeFrom: date,
  );

  Future<void> changeDay(String date, Json change) =>
      _updateDays('/api/v1/custom-plan-days/$date/meals', change);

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
  return CustomNutritionApi(
    ref.watch(dioProvider),
    ref.watch(personalDataStoreProvider),
  );
});

final customDayProvider = FutureProvider.autoDispose.family<Json?, String>((
  ref,
  date,
) {
  ref.watch(planOfflineProvider);
  ref.watch(outboxCountsProvider);
  return ref.watch(customNutritionApiProvider).day(date);
});

final customPendingProvider = StreamProvider.autoDispose<Map<int, String>>(
  (ref) => ref.watch(outboxStoreProvider).watchCustomPlanCreates(),
);

bool isPlanConflict(Object error) =>
    error is DioException &&
    error.response?.data is Map &&
    jsonObject(error.response?.data)['code'] == 'CUSTOM_PLAN_CONFLICT';
