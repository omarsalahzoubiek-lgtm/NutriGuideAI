import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/features/today/presentation/assistant_today_card.dart';

import '../../support/pump_screen.dart';

void main() {
  testWidgets('current meal card uses the existing meal and opens topics', (
    WidgetTester tester,
  ) async {
    String? opened;
    String? spoken;
    await pumpScreen(
      tester,
      Scaffold(
        body: AssistantTodayCard(
          mealName: 'شوربة عدس',
          onOpen: (topic) => opened = topic,
          onVoice: (topic) => spoken = topic,
        ),
      ),
      logicalSize: const Size(320, 640),
    );
    expect(find.text('شوربة عدس'), findsOneWidget);
    await tester.tap(find.byKey(const Key('today-assistant')));
    expect(opened, 'current');
    await tester.tap(find.byKey(const Key('today-assistant-voice')));
    expect(spoken, 'current');
    expect(tester.takeException(), isNull);
  });

  testWidgets('no meal or summary produces a general prompt', (tester) async {
    String? opened;
    await pumpScreen(
      tester,
      Scaffold(
        body: AssistantTodayCard(
          onOpen: (topic) => opened = topic,
          onVoice: (_) {},
        ),
      ),
    );
    expect(find.byKey(const Key('today-assistant-meal')), findsNothing);
    await tester.tap(find.byKey(const Key('today-assistant')));
    expect(opened, 'general');
  });

  testWidgets('a saved summary offers review without generating a plan', (
    WidgetTester tester,
  ) async {
    String? opened;
    await pumpScreen(
      tester,
      Scaffold(
        body: AssistantTodayCard(
          hasSummary: true,
          onOpen: (topic) => opened = topic,
          onVoice: (_) {},
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('today-assistant')));
    expect(opened, 'summary');
  });
}
