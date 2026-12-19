import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/network/app_failure.dart';
import 'sse.dart';

enum AssistantAccess { local, needsConsent, allowed, restricted }

class AssistantRequest {
  final CancelToken _token = CancelToken();
  bool get isCancelled => _token.isCancelled;
  void cancel([Object? reason]) => _token.cancel(reason);
}

Future<AppFailure?> assistantNetworkFailure(Object error) async =>
    error is DioException
    ? mapDioException(await decodeStreamFailure(error))
    : null;

/// Posts a question and reads the SSE body. The audio is not kept.
class AssistantApi {
  const AssistantApi(this._dio);

  final Dio _dio;

  Future<List<SseEvent>> chat(String text, {String locale = 'ar'}) =>
      streamChat(<Map<String, String>>[
        <String, String>{'role': 'user', 'text': text},
      ], locale: locale).toList();

  /// Decode UTF-8 across network chunks and emit each complete SSE frame.
  Stream<SseEvent> streamChat(
    List<Map<String, String>> messages, {
    required String locale,
    AssistantRequest? cancelToken,
    bool localOnly = false,
  }) async* {
    final response = await _dio.post<ResponseBody>(
      '/api/v1/assistant/chat',
      data: <String, Object>{
        'messages': localOnly ? [messages.last] : messages,
        'locale': locale,
      },
      options: Options(
        responseType: ResponseType.stream,
        receiveTimeout: const Duration(seconds: 75),
        headers: <String, String>{
          'Accept': 'text/event-stream',
          if (localOnly) 'X-Assistant-Mode': 'local',
        },
      ),
      cancelToken: cancelToken?._token,
    );
    final body = response.data;
    if (body == null) throw const FormatException('Empty assistant stream');
    yield* parseSseStream(utf8.decoder.bind(body.stream));
  }

  Future<String> transcribe(
    List<int> bytes, {
    required int seconds,
    String mimeType = 'audio/mp4',
  }) async {
    final extension = switch (mimeType) {
      'audio/mp4' => 'm4a',
      'audio/webm' => 'webm',
      _ => throw ArgumentError('Unsupported recording format'),
    };
    if (bytes.isEmpty ||
        bytes.length > 1000000 ||
        seconds < 1 ||
        seconds > 60) {
      throw ArgumentError('Recording outside upload limits');
    }
    final form = FormData.fromMap(<String, Object>{
      'audio': MultipartFile.fromBytes(
        bytes,
        filename: 'voice.$extension',
        contentType: DioMediaType.parse(mimeType),
      ),
      'duration_seconds': seconds,
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/assistant/transcribe',
      data: form,
    );
    return response.data?['text'] as String? ?? '';
  }

  Future<void> acceptConsent() => _dio.post<void>(
    '/api/v1/ai/consent',
    options: Options(headers: <String, String>{'X-AI-Consent-Version': '2'}),
  );

  Future<AssistantAccess> access() async {
    final result = await _dio.get<Map<String, dynamic>>('/api/v1/ai/status');
    final data = result.data;
    if (data == null || data['age_ok'] is! bool || data['enabled'] is! bool) {
      throw const FormatException('Invalid AI status');
    }
    if (data['age_ok'] != true) return AssistantAccess.restricted;
    if (data['enabled'] != true) return AssistantAccess.local;
    return data['consent_at'] == null
        ? AssistantAccess.needsConsent
        : AssistantAccess.allowed;
  }

  Future<void> feedback(String messageId, {required bool up}) {
    return _dio.post<void>(
      '/api/v1/assistant/feedback',
      data: <String, String>{
        'message_id': messageId,
        'rating': up ? 'up' : 'down',
      },
    );
  }
}

/// Send at most three complete recent exchanges plus the new user message.
List<Map<String, String>> assistantRequestMessages(
  Iterable<({String role, String text})> previous,
  String question,
) {
  final history = previous.toList();
  final turns = <Map<String, String>>[];
  String bounded(String text) => String.fromCharCodes(text.runes.take(2000));
  for (var i = history.length - 1; i > 0 && turns.length < 6; i--) {
    final reply = history[i];
    final ask = history[i - 1];
    if (reply.role != 'assistant' ||
        ask.role != 'user' ||
        reply.text.trim().isEmpty ||
        ask.text.trim().isEmpty) {
      continue;
    }
    turns.insertAll(0, <Map<String, String>>[
      <String, String>{'role': 'user', 'text': bounded(ask.text)},
      <String, String>{'role': 'model', 'text': bounded(reply.text)},
    ]);
    i--;
  }
  return <Map<String, String>>[
    ...turns,
    <String, String>{'role': 'user', 'text': question},
  ];
}

/// Turns SSE events into the text, cards and sources a bubble shows.
class ParsedReply {
  const ParsedReply({
    required this.text,
    required this.cards,
    required this.sources,
    this.error,
  });

  final String text;
  final List<Map<String, Object?>> cards;
  final List<Map<String, Object?>> sources;
  final String? error;
}

ParsedReply parseReply(List<SseEvent> events) {
  final text = StringBuffer();
  final cards = <Map<String, Object?>>[];
  final sources = <Map<String, Object?>>[];
  String? error;
  for (final event in events) {
    final Object? decoded = event.data.isEmpty ? null : jsonDecode(event.data);
    if (event.name == 'token' && decoded is Map) {
      text.write(decoded['text'] ?? '');
    } else if (event.name == 'card' && decoded is Map) {
      cards.add(decoded.cast<String, Object?>());
    } else if (event.name == 'sources' && decoded is Map) {
      final listed = decoded['sources'];
      if (listed is List) {
        for (final item in listed) {
          if (item is Map) sources.add(item.cast<String, Object?>());
        }
      }
    } else if (event.name == 'error' && decoded is Map) {
      error = decoded['code'] as String?;
    }
  }
  return ParsedReply(
    text: text.toString(),
    cards: cards,
    sources: sources,
    error: error,
  );
}
