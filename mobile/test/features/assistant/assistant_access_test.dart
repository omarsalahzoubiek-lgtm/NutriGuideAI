import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/theme/app_theme.dart';
import 'package:nutriguide/features/assistant/data/assistant_api.dart';
import 'package:nutriguide/features/assistant/data/voice_capture.dart';
import 'package:nutriguide/features/assistant/presentation/assistant_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/pump_screen.dart';

class _NoCapture extends Fake implements VoiceCapture {}

class _Server {
  _Server({
    this.enabled = false,
    this.adult = true,
    this.consent = false,
    this.failStatus = false,
  }) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          requests.add(request);
          if (request.path.endsWith('/ai/status')) {
            if (failStatus) {
              handler.reject(
                DioException(
                  requestOptions: request,
                  type: DioExceptionType.connectionError,
                ),
              );
              return;
            }
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'enabled': enabled,
                  'age_ok': adult,
                  'consent_at': consent ? '2026-12-15T00:00:00Z' : null,
                },
              ),
            );
            return;
          }
          if (request.path.endsWith('/assistant/chat')) {
            final local = request.headers['X-Assistant-Mode'] == 'local';
            final wire = local
                ? 'event: token\ndata: {"text":"رد موثوق"}\n\nevent: done\ndata: {}\n\n'
                : 'event: error\ndata: {"code":"AI_UNAVAILABLE"}\n\n';
            handler.resolve(
              Response<ResponseBody>(
                requestOptions: request,
                statusCode: 200,
                data: ResponseBody.fromBytes(utf8.encode(wire), 200),
              ),
            );
            return;
          }
          handler.reject(DioException(requestOptions: request));
        },
      ),
    );
    addTearDown(dio.close);
  }
  final dio = Dio();
  final bool enabled;
  final bool adult;
  final bool consent;
  bool failStatus;
  final requests = <RequestOptions>[];
  AssistantScreen get screen =>
      AssistantScreen(api: AssistantApi(dio), capture: _NoCapture());
}

Future<void> _ask(WidgetTester tester, String question) async {
  await tester.enterText(find.byType(TextField), question);
  await tester.pump();
  await tester.tap(find.byKey(const Key('assistant-send')));
  await tester.pumpAndSettle();
}

void main() {
  for (final lang in ['ar', 'en']) {
    for (final dark in [false, true]) {
      testWidgets('server-only chat $lang dark=$dark on a small phone', (
        tester,
      ) async {
        final server = _Server();
        await pumpScreen(
          tester,
          server.screen,
          locale: Locale(lang),
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          logicalSize: const Size(320, 640),
        );
        expect(find.byKey(const Key('ai-consent')), findsNothing);
        expect(find.byKey(const Key('assistant-mic')), findsNothing);
        expect(server.requests.single.path, '/api/v1/ai/status');
        await _ask(tester, 'مرحبا');
        expect(find.text('رد موثوق'), findsOneWidget);
        await _ask(tester, 'كم باقي من سعراتي؟');
        expect(server.requests.length, 3);
        final request = server.requests.last;
        expect(request.headers['X-Assistant-Mode'], 'local');
        expect((request.data as Map)['messages'], [
          {'role': 'user', 'text': 'كم باقي من سعراتي؟'},
        ]);
        expect(
          (await SharedPreferences.getInstance()).getBool(assistantConsentKey),
          isNull,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('an adult may choose app-only chat without agreeing to AI', (
    tester,
  ) async {
    final server = _Server(enabled: true);
    await pumpScreen(tester, server.screen);
    expect(find.byKey(const Key('ai-consent')), findsOneWidget);
    await tester.tap(find.byKey(const Key('assistant-use-local')));
    await tester.pumpAndSettle();
    await _ask(tester, 'مرحبا');
    expect(find.text('رد موثوق'), findsOneWidget);
    expect(server.requests.map((r) => r.path), [
      '/api/v1/ai/status',
      '/api/v1/assistant/chat',
    ]);
    expect(server.requests.last.headers['X-Assistant-Mode'], 'local');
  });

  testWidgets(
    'failed AI stream offers explicit local retry without duplicate question',
    (tester) async {
      final server = _Server(enabled: true, consent: true);
      await pumpScreen(tester, server.screen);
      await _ask(tester, 'سؤال تجريبي');
      expect(server.requests.last.headers['X-Assistant-Mode'], isNull);
      expect(find.byKey(const Key('assistant-error')), findsOneWidget);
      await tester.tap(find.byKey(const Key('assistant-retry-local')));
      await tester.pumpAndSettle();
      expect(server.requests.last.headers['X-Assistant-Mode'], 'local');
      expect(find.text('سؤال تجريبي'), findsOneWidget);
      expect(find.text('رد موثوق'), findsOneWidget);
      expect(find.byKey(const Key('assistant-error')), findsNothing);
    },
  );

  testWidgets('missing status never shows a misleading consent request', (
    tester,
  ) async {
    final server = _Server(failStatus: true);
    await pumpScreen(tester, server.screen);
    expect(find.byKey(const Key('ai-consent')), findsNothing);
    expect(find.byType(TextField), findsNothing);
    server.failStatus = false;
    await tester.tap(find.byKey(const Key('assistant-reload')));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('age restriction is respected even when AI is off', (
    tester,
  ) async {
    final server = _Server(adult: false);
    await pumpScreen(tester, server.screen);
    expect(find.textContaining('18'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byKey(const Key('assistant-use-local')), findsNothing);
    expect(server.requests.length, 1);
  });
}
