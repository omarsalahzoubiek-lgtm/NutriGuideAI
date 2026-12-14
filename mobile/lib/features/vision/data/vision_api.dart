import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/app_failure.dart';

class VisionException implements Exception {
  const VisionException(this.code, {this.detail, this.network = false});

  final String code;
  final String? detail;
  final bool network;
}

class VisionAlternative {
  const VisionAlternative({required this.ingredientId, required this.label});

  final int ingredientId;
  final String label;
}

class VisionItem {
  const VisionItem({
    required this.nameEn,
    required this.nameAr,
    required this.grams,
    required this.confidence,
    this.ingredientId,
    this.ingredientLabel,
    this.alternatives = const <VisionAlternative>[],
  });

  final String nameEn;
  final String nameAr;
  final double grams;
  final String confidence;
  final int? ingredientId;
  final String? ingredientLabel;
  final List<VisionAlternative> alternatives;
}

class VisionNutrition {
  const VisionNutrition({
    this.energyKcal,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.sodiumMg,
    this.complete = false,
  });

  final double? energyKcal;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final double? sodiumMg;
  final bool complete;
}

class VisionCandidate {
  const VisionCandidate({
    required this.mealId,
    required this.name,
    required this.score,
    required this.nutrition,
    required this.eligible,
  });

  final int mealId;
  final String name;
  final double score;
  final VisionNutrition nutrition;
  final bool eligible;
}

class MealVision {
  const MealVision({
    required this.isFood,
    required this.dishNameAr,
    required this.dishNameEn,
    required this.confidence,
    required this.items,
    required this.candidates,
    required this.nutrition,
    required this.eligible,
    required this.slot,
    required this.model,
  });

  final bool isFood;
  final String dishNameAr;
  final String dishNameEn;
  final String confidence;
  final List<VisionItem> items;
  final List<VisionCandidate> candidates;
  final VisionNutrition nutrition;
  final bool eligible;
  final String slot;
  final String model;
}

class LabelVision {
  const LabelVision({required this.per100, required this.isDrink, this.name});

  final String? name;
  final bool isDrink;
  final Map<String, double?> per100;
}

class AiStatus {
  const AiStatus({
    required this.enabled,
    required this.consent,
    required this.ageOk,
    required this.visionRemaining,
    this.resetsAt,
  });

  final bool enabled;
  final bool consent;
  final bool ageOk;
  final int visionRemaining;
  final String? resetsAt;
}

class VisionApi {
  VisionApi(this._dio);

  final Dio _dio;

  Future<AiStatus> status() {
    return _guard(() async {
      final response = await _dio.get<Object>('/api/v1/ai/status');
      final data = _map(response.data);
      final vision = data['vision'];
      return AiStatus(
        enabled: data['enabled'] == true,
        consent: data['consent_at'] != null,
        ageOk: data['age_ok'] == true,
        visionRemaining: vision is Map
            ? (vision['remaining'] as num?)?.toInt() ?? 0
            : 0,
        resetsAt: data['resets_at'] as String?,
      );
    });
  }

  Future<void> consent() {
    return _guard(() async {
      await _dio.post<Object>(
        '/api/v1/ai/consent',
        options: Options(
          headers: <String, String>{'X-AI-Consent-Version': '2'},
        ),
      );
    });
  }

  Future<MealVision> meal(Uint8List jpeg) {
    return _guard(() async {
      final response = await _dio.post<Object>(
        '/api/v1/vision/meal',
        data: FormData.fromMap(<String, Object>{
          'image': MultipartFile.fromBytes(
            jpeg,
            filename: 'plate.jpg',
            contentType: DioMediaType('image', 'jpeg'),
          ),
        }),
        options: Options(receiveTimeout: const Duration(seconds: 60)),
      );
      return _meal(response.data);
    });
  }

  Future<LabelVision> label(Uint8List jpeg) {
    return _guard(() async {
      final response = await _dio.post<Object>(
        '/api/v1/vision/label',
        data: FormData.fromMap(<String, Object>{
          'image': MultipartFile.fromBytes(
            jpeg,
            filename: 'label.jpg',
            contentType: DioMediaType('image', 'jpeg'),
          ),
        }),
        options: Options(receiveTimeout: const Duration(seconds: 60)),
      );
      return _label(response.data);
    });
  }

  Future<List<VisionAlternative>> searchIngredients(String query) {
    return _guard(() async {
      final response = await _dio.get<Object>(
        '/api/v1/ingredients',
        queryParameters: <String, Object>{'q': query, 'limit': 8},
      );
      final data = _map(response.data);
      final items = data['items'];
      if (items is! List) {
        return const <VisionAlternative>[];
      }
      return <VisionAlternative>[
        for (final item in items)
          if (item is Map)
            VisionAlternative(
              ingredientId: (item['ingredient_id'] as num).toInt(),
              label: item['name'] as String? ?? '',
            ),
      ];
    });
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on VisionException {
      rethrow;
    } on DioException catch (error) {
      throw switch (mapDioException(error)) {
        NetworkUnavailable() ||
        Timeout() => const VisionException('NETWORK', network: true),
        ApiProblem(:final code, :final detail) => VisionException(
          code,
          detail: detail,
        ),
        UnexpectedResponse() => const VisionException('UNEXPECTED'),
      };
    }
  }
}

Map<String, Object?> _map(Object? data) {
  if (data is! Map) {
    throw const VisionException('UNEXPECTED');
  }
  return data.map((key, value) => MapEntry(key.toString(), value));
}

double? _num(Object? value) => value is num ? value.toDouble() : null;

VisionNutrition _nutrition(Object? raw) {
  final data = raw is Map ? _map(raw) : const <String, Object?>{};
  return VisionNutrition(
    energyKcal: _num(data['energy_kcal']),
    proteinG: _num(data['protein_g']),
    carbsG: _num(data['carbs_g']),
    fatG: _num(data['fat_g']),
    sodiumMg: _num(data['sodium_mg']),
    complete: data['complete'] == true,
  );
}

MealVision _meal(Object? raw) {
  final data = _map(raw);
  final items = data['items'];
  final candidates = data['candidates'];
  final safety = data['safety'];
  return MealVision(
    isFood: data['is_food'] == true,
    dishNameAr: data['dish_name_ar'] as String? ?? '',
    dishNameEn: data['dish_name_en'] as String? ?? '',
    confidence: data['confidence'] as String? ?? 'low',
    items: <VisionItem>[
      if (items is List)
        for (final item in items)
          if (item is Map) _item(_map(item)),
    ],
    candidates: <VisionCandidate>[
      if (candidates is List)
        for (final item in candidates)
          if (item is Map) _candidate(_map(item)),
    ],
    nutrition: _nutrition(data['nutrition']),
    eligible: safety is Map && safety['eligible'] == true,
    slot: data['slot'] as String? ?? 'LUNCH',
    model: data['model'] as String? ?? '',
  );
}

VisionItem _item(Map<String, Object?> data) {
  final alternatives = data['alternatives'];
  return VisionItem(
    nameEn: data['name_en'] as String? ?? '',
    nameAr: data['name_ar'] as String? ?? '',
    grams: _num(data['grams']) ?? 0,
    confidence: data['confidence'] as String? ?? 'low',
    ingredientId: (data['ingredient_id'] as num?)?.toInt(),
    ingredientLabel: data['ingredient_label'] as String?,
    alternatives: <VisionAlternative>[
      if (alternatives is List)
        for (final item in alternatives)
          if (item is Map)
            VisionAlternative(
              ingredientId: (item['ingredient_id'] as num).toInt(),
              label: item['label'] as String? ?? '',
            ),
    ],
  );
}

VisionCandidate _candidate(Map<String, Object?> data) {
  final safety = data['safety'];
  return VisionCandidate(
    mealId: (data['meal_id'] as num).toInt(),
    name: data['name'] as String? ?? '',
    score: _num(data['score']) ?? 0,
    nutrition: _nutrition(data['nutrition']),
    eligible: safety is Map && safety['eligible'] == true,
  );
}

LabelVision _label(Object? raw) {
  final data = _map(raw);
  final per100 = data['per100'];
  final values = per100 is Map ? _map(per100) : const <String, Object?>{};
  return LabelVision(
    name: data['name'] as String?,
    isDrink: data['is_drink'] == true,
    per100: <String, double?>{
      for (final entry in values.entries) entry.key: _num(entry.value),
    },
  );
}
