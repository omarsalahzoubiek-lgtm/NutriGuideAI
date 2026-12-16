// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/import_text.dart';
import '../models/label_vision_out.dart';
import '../models/meal_vision_out.dart';

part 'vision_client.g.dart';

@RestApi()
abstract class VisionClient {
  factory VisionClient(Dio dio, {String? baseUrl}) = _VisionClient;

  /// Transcribe Plan Photo.
  ///
  /// Transcribe a plan photo for explicit review. Does not save or activate it.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND, VALIDATION_ERROR, AI_DISABLED, AI_CONSENT_REQUIRED, AI_AGE_RESTRICTED, AI_QUOTA_EXCEEDED, AI_BUSY, AI_UNAVAILABLE, AI_BLOCKED.
  @POST('/api/v1/vision/custom-plan')
  Future<ImportText> transcribePlanPhoto();

  /// Recognize Label Photo.
  ///
  /// Read per-100 g values from a nutrition-label photo (jpeg, png or webp, at most 2 MB). Null means the label did not print that value. The user confirms, then POST /products/{barcode}/label saves it. The image is not stored. `model` is the id that answered.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND, VALIDATION_ERROR, AI_DISABLED, AI_CONSENT_REQUIRED, AI_AGE_RESTRICTED, AI_QUOTA_EXCEEDED, AI_BUSY, AI_UNAVAILABLE, AI_BLOCKED.
  @POST('/api/v1/vision/label')
  Future<LabelVisionOut> recognizeLabelPhoto();

  /// Recognize Meal Photo.
  ///
  /// Identify a plate from one jpeg, png or webp image of at most 2 MB. The server strips EXIF and downscales to 1024 px, then asks the vision model to name foods and estimate grams only. Nutrition and the safety verdict are computed here. The image is not stored. `model` is the id that answered (the fallback model when the primary ended in 503 or 504). candidates are the top 3 catalog meals with score at least 0.35.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND, VALIDATION_ERROR, AI_DISABLED, AI_CONSENT_REQUIRED, AI_AGE_RESTRICTED, AI_QUOTA_EXCEEDED, AI_BUSY, AI_UNAVAILABLE, AI_BLOCKED.
  @POST('/api/v1/vision/meal')
  Future<MealVisionOut> recognizeMealPhoto();
}
