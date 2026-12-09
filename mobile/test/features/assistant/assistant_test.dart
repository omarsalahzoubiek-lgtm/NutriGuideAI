import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/features/assistant/data/assistant_api.dart';
import 'package:nutriguide/features/assistant/data/assistant_history_store.dart';
import 'package:nutriguide/features/assistant/data/sse.dart';
import 'package:nutriguide/features/assistant/data/voice_capture.dart';
import 'package:nutriguide/features/assistant/presentation/chat_view.dart';
import 'package:nutriguide/features/assistant/presentation/history_view.dart';
import 'package:nutriguide/features/assistant/presentation/voice_controller.dart';

import '../../support/pump_screen.dart';

void main() {
  test('sse events stay in order', () {
    final events = parseSse(
      'event: sources\n'
      'data: {"sources":[{"id":"who-sodium-2012"}]}\n'
      '\n'
      'event: token\n'
      'data: {"text":"أقل من 2 غ"}\n'
      '\n'
      'event: done\n'
      'data: {}\n'
      '\n',
    );
    expect(events.map((SseEvent event) => event.name), <String>[
      'sources',
      'token',
      'done',
    ]);
    final reply = parseReply(events);
    expect(reply.text, 'أقل من 2 غ');
    expect(reply.sources.single['id'], 'who-sodium-2012');
  });

  test('stream parser handles split CRLF frames', () async {
    final events = await parseSseStream(
      Stream<String>.fromIterable(<String>[
        'event: to',
        'ken\r\ndata: {"text":"أه',
        'لا"}\r\n\r',
        '\nevent: done\ndata: {}\n\n',
      ]),
    ).toList();
    expect(events.map((event) => event.name), <String>['token', 'done']);
    expect(parseReply(events).text, 'أهلا');
  });

  test('history sends three complete exchanges with model roles', () {
    final history = <({String role, String text})>[
      for (var i = 0; i < 5; i++) ...[
        (role: 'user', text: 'Question $i'),
        (role: 'assistant', text: 'Answer $i'),
      ],
      (role: 'user', text: 'Unanswered'),
    ];
    final messages = assistantRequestMessages(history, 'Follow up');
    expect(messages.length, 7);
    expect(messages.first['text'], 'Question 2');
    expect(messages[1]['role'], 'model');
    expect(messages.last['text'], 'Follow up');
  });

  testWidgets('welcome chips and a reviewed voice transcript', (
    WidgetTester tester,
  ) async {
    String? sent;
    await pumpScreen(
      tester,
      AssistantChatView(
        messages: const <ChatMessageView>[],
        onSend: (String text) => sent = text,
        onTranscribe: () async => 'شن نتعشى',
      ),
    );
    expect(find.text('مرحبًا، أنا المرشد'), findsOneWidget);
    expect(find.text('كم الملح المسموح في اليوم؟'), findsOneWidget);
    await tester.tap(find.byKey(const Key('assistant-mic')));
    await tester.pump();
    expect(find.text('شن نتعشى'), findsOneWidget);
    expect(sent, isNull);
    await tester.tap(find.byKey(const Key('assistant-send')));
    await tester.pump();
    expect(sent, 'شن نتعشى');
  });

  testWidgets('source, urgent, meals and swap confirm', (
    WidgetTester tester,
  ) async {
    ChatCardView? confirmed;
    await pumpScreen(
      tester,
      AssistantChatView(
        messages: const <ChatMessageView>[
          ChatMessageView(
            role: 'assistant',
            text: 'أقل من 2 غرام صوديوم.',
            sources: <ChatSource>[
              ChatSource(
                id: 'who-sodium-2012',
                title: 'الصوديوم في اليوم',
                excerpt: 'أقل من 2 غرام',
              ),
            ],
            cards: <ChatCardView>[
              ChatCardView(type: 'urgent'),
              ChatCardView(
                type: 'out_of_scope',
                suggestions: <String>[
                  'كم الصوديوم؟',
                  'شن ناكل؟',
                  'كيف أقرأ البطاقة؟',
                ],
              ),
              ChatCardView(type: 'meal_list', title: 'عشا خفيف'),
              ChatCardView(
                type: 'swap_proposal',
                title: 'بدّل العشاء',
                planItemId: 7,
                mealId: 3,
              ),
            ],
          ),
        ],
        onSend: (_) {},
        onConfirm: (ChatCardView card) async {
          confirmed = card;
          return true;
        },
      ),
      logicalSize: const Size(320, 900),
    );
    expect(find.byKey(const Key('source-who-sodium-2012')), findsOneWidget);
    await tester.tap(find.byKey(const Key('source-who-sodium-2012')));
    await tester.pumpAndSettle();
    expect(find.text('أقل من 2 غرام'), findsOneWidget);
    await tester.tap(find.byType(ModalBarrier).first);
    await tester.pumpAndSettle();
    expect(find.text('اتصال بالإسعاف 191'), findsOneWidget);
    expect(find.byKey(const Key('card-meals')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('card-swap-confirm')));
    expect(find.text('BREAKFAST'), findsNothing);
    await tester.tap(find.byKey(const Key('card-swap-confirm')));
    await tester.pumpAndSettle();
    expect(confirmed?.planItemId, 7);
    expect(confirmed?.mealId, 3);
    expect(find.text('تم الاستبدال'), findsOneWidget);
  });

  testWidgets('history deletes one conversation and all of them', (
    WidgetTester tester,
  ) async {
    var titles = <ConversationSummary>[
      const ConversationSummary(id: 1, title: 'سؤال الصوديوم'),
      const ConversationSummary(id: 2, title: 'سؤال العشاء'),
    ];
    int? opened;
    await tester.pumpWidget(const SizedBox.shrink());
    Future<void> pump() {
      return pumpScreen(
        tester,
        AssistantHistoryView(
          conversations: titles,
          onOpen: (int id) => opened = id,
          onDelete: (int id) =>
              titles = titles.where((c) => c.id != id).toList(),
          onDeleteAll: () => titles = <ConversationSummary>[],
        ),
      );
    }

    await pump();
    expect(find.text('سؤال الصوديوم'), findsOneWidget);
    await tester.tap(find.text('سؤال العشاء'));
    expect(opened, 2);
    await tester.tap(find.byKey(const Key('history-delete-0')));
    await pump();
    expect(find.text('سؤال الصوديوم'), findsNothing);
    await tester.tap(find.byKey(const Key('assistant-delete-all')));
    await pump();
    expect(find.text('سؤال العشاء'), findsNothing);
  });

  testWidgets('a denied microphone stays on the denied state', (
    WidgetTester tester,
  ) async {
    final voice = _voice(allowed: false);
    await _pumpVoice(tester, voice);
    await tester.tap(find.byKey(const Key('assistant-mic')));
    await tester.pump();
    expect(find.byKey(const Key('assistant-mic-denied')), findsOneWidget);
    expect(find.byKey(const Key('assistant-recording')), findsNothing);
    voice.dispose();
  });

  testWidgets('the recording timer advances and cancel drops the clip', (
    WidgetTester tester,
  ) async {
    var transcribed = 0;
    final voice = _voice(
      onText: (_) async {
        transcribed += 1;
        return 'لا';
      },
    );
    await _pumpVoice(tester, voice);
    await tester.tap(find.byKey(const Key('assistant-mic')));
    await tester.pump();
    expect(find.byKey(const Key('assistant-recording')), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('0:02'), findsOneWidget);
    await tester.tap(find.byKey(const Key('assistant-voice-cancel')));
    await tester.pump();
    expect(find.byKey(const Key('assistant-recording')), findsNothing);
    expect(transcribed, 0);
    expect(find.text('شن نتعشى'), findsNothing);
    voice.dispose();
  });

  testWidgets('a transcript lands in the box and the audio file is deleted', (
    WidgetTester tester,
  ) async {
    String? sent;
    final file = File('${Directory.systemTemp.path}/ng-voice-test.bin');
    file.writeAsBytesSync(<int>[1, 2, 3]);
    final voice = _voice(
      clip: VoiceClip(file.path, 2),
      onText: (_) async => 'شن نتعشى',
    );
    addTearDown(voice.dispose);
    await pumpScreen(
      tester,
      AssistantChatView(
        messages: const <ChatMessageView>[],
        onSend: (String text) => sent = text,
        voice: voice,
      ),
    );
    await tester.tap(find.byKey(const Key('assistant-mic')));
    await tester.pump();
    expect(find.byKey(const Key('assistant-recording')), findsOneWidget);
    await voice.tap();
    await tester.pump();
    expect(find.text('شن نتعشى'), findsOneWidget);
    expect(sent, isNull);
    expect(file.existsSync(), isFalse);
  });
}

VoiceController _voice({
  bool allowed = true,
  VoiceClip? clip,
  Future<String> Function(VoiceClip clip)? onText,
}) {
  return VoiceController(
    capture: _FakeCapture(allowed: allowed, clip: clip),
    rationaleSeen: true,
    transcribe: onText ?? (_) async => '',
  );
}

Future<void> _pumpVoice(WidgetTester tester, VoiceController voice) {
  return pumpScreen(
    tester,
    AssistantChatView(
      messages: const <ChatMessageView>[],
      onSend: (_) {},
      voice: voice,
    ),
  );
}

class _FakeCapture implements VoiceCapture {
  _FakeCapture({required this.allowed, this.clip});

  final bool allowed;
  final VoiceClip? clip;

  @override
  Future<bool> ensurePermission() async => allowed;

  @override
  Future<void> start() async {}

  @override
  Future<VoiceClip?> stop() async => clip;

  @override
  Future<void> cancel() async {}
}
