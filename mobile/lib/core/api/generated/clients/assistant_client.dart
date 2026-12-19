// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/chat_in.dart';
import '../models/feedback_in.dart';
import '../models/feedback_out.dart';
import '../models/transcript_out.dart';

part 'assistant_client.g.dart';

@RestApi()
abstract class AssistantClient {
  factory AssistantClient(Dio dio, {String? baseUrl}) = _AssistantClient;

  /// Chat.
  ///
  /// Server-sent events: token, card, sources, done, error. Red-flag and out-of-scope turns do not call the model. The 25s budget is the wait for the first token or tool call. Message text is not stored.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND, VALIDATION_ERROR, AI_DISABLED, AI_CONSENT_REQUIRED, AI_AGE_RESTRICTED, AI_QUOTA_EXCEEDED, AI_BUSY, AI_UNAVAILABLE, AI_BLOCKED.
  ///
  /// [xAssistantMode] - Use local for adult app-only answers with no AI provider or prior turns.
  @POST('/api/v1/assistant/chat')
  Future<void> chat({
    @Body() required ChatIn body,
    @Header('X-Assistant-Mode') String? xAssistantMode,
  });

  /// Submit Feedback.
  ///
  /// Store a thumbs rating. The message text is not sent and not stored.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND, VALIDATION_ERROR, AI_DISABLED, AI_CONSENT_REQUIRED, AI_AGE_RESTRICTED, AI_QUOTA_EXCEEDED, AI_BUSY, AI_UNAVAILABLE, AI_BLOCKED.
  @POST('/api/v1/assistant/feedback')
  Future<FeedbackOut> submitFeedback({
    @Body() required FeedbackIn body,
  });

  /// Transcribe.
  ///
  /// Turn one short recording into text for the user to review. Counted as a chat. The audio is not stored. At most 60 seconds and 1 MB.
  /// Error codes: UNAUTHORIZED, PROFILE_NOT_FOUND, VALIDATION_ERROR, AI_DISABLED, AI_CONSENT_REQUIRED, AI_AGE_RESTRICTED, AI_QUOTA_EXCEEDED, AI_BUSY, AI_UNAVAILABLE, AI_BLOCKED.
  @POST('/api/v1/assistant/transcribe')
  Future<TranscriptOut> transcribe();
}
