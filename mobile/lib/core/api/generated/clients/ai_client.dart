// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/ai_consent_out.dart';
import '../models/ai_status_out.dart';

part 'ai_client.g.dart';

@RestApi()
abstract class AiClient {
  factory AiClient(Dio dio, {String? baseUrl}) = _AiClient;

  /// Withdraw Ai Consent.
  ///
  /// Withdraw the AI consent; AI routes refuse until it is given again.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND.
  @DELETE('/api/v1/ai/consent')
  Future<void> withdrawAiConsent();

  /// Give Ai Consent.
  ///
  /// Accept AI terms for the configured provider. Groq requires the updated consent notice (X-AI-Consent-Version: 2). Adults only.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND, AI_DISABLED, AI_AGE_RESTRICTED, AI_CONSENT_REQUIRED.
  @POST('/api/v1/ai/consent')
  Future<AiConsentOut> giveAiConsent();

  /// Get Ai Status.
  ///
  /// Whether AI features are on, the user's consent and age check, and today's remaining chat and photo requests. Quotas reset at the user's local midnight (resets_at). Works when AI is off so the app can hide the features.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND.
  @GET('/api/v1/ai/status')
  Future<AiStatusOut> getAiStatus();
}
