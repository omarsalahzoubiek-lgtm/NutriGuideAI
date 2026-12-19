import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/features/assistant/data/assistant_api.dart';
import 'package:nutriguide/features/assistant/data/voice_capture.dart';
import 'package:nutriguide/features/assistant/presentation/voice_controller.dart';

class _Mic implements ManagedVoiceCapture {
  final permission = Completer<bool>();
  final released = Completer<void>();
  bool started = false;
  bool cancelled = false;
  @override
  Future<bool> ensurePermission() => permission.future;
  @override
  Future<void> start() async => started = true;
  @override
  Future<void> cancel() async => cancelled = true;
  @override
  Future<VoiceClip?> stop() async => null;
  @override
  Future<void> dispose() async => released.complete();
}

void main() {
  for (final type in ['audio/mp4', 'audio/webm']) {
    test('uploads $type using its correct filename for review', () async {
      final dio = Dio();
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, '/api/v1/assistant/transcribe');
            final form = options.data as FormData;
            expect(form.fields.single.key, 'duration_seconds');
            expect(form.fields.single.value, '3');
            final file = form.files.single;
            expect(file.key, 'audio');
            expect(
              file.value.filename,
              type == 'audio/mp4' ? 'voice.m4a' : 'voice.webm',
            );
            expect(file.value.contentType.toString(), type);
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: {'text': 'ما هي الوجبة القادمة؟'},
              ),
            );
          },
        ),
      );
      expect(
        await AssistantApi(dio)
            .transcribe([1, 2, 3], seconds: 3, mimeType: type),
        'ما هي الوجبة القادمة؟',
      );
    });
  }

  test('unsupported, empty or overlong clips cannot be uploaded', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final api = AssistantApi(dio);
    await expectLater(api.transcribe([], seconds: 1), throwsArgumentError);
    await expectLater(api.transcribe([1], seconds: 61), throwsArgumentError);
    await expectLater(
      api.transcribe([1], seconds: 1, mimeType: 'text/html'),
      throwsArgumentError,
    );
    await expectLater(
      api.transcribe(List.filled(1000001, 0), seconds: 1),
      throwsArgumentError,
    );
  });

  for (final active in [false, true]) {
    test(
      'closing chat releases mic without upload (recording=$active)',
      () async {
        final mic = _Mic();
        final voice = VoiceController(
          capture: mic,
          rationaleSeen: true,
          transcribe: (_) async => fail('unexpected upload'),
        );
        final start = voice.tap();
        if (active) {
          mic.permission.complete(true);
          await start;
        }
        voice.dispose();
        if (!active) {
          mic.permission.complete(true);
          await start;
        }
        await mic.released.future;
        expect(mic.started, active);
        expect(mic.cancelled, active);
      },
    );
  }
}
