import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/app/smart_add.dart';
import 'package:nutriguide/core/theme/app_theme.dart';

import '../support/pump_app.dart';
import '../support/pump_screen.dart';

void main() {
  Widget host() {
    return Scaffold(
      body: Builder(
        builder: (BuildContext context) => Center(
          child: SmartAddButton(
            onTap: () => unawaited(showSmartAddSheet(context)),
            onLongPress: () => unawaited(showSmartAddSheet(context)),
          ),
        ),
      ),
    );
  }

  testNutriguide('the custom plan opens as a dedicated editor', (tester) async {
    await pumpScreen(tester, host(), logicalSize: const Size(320, 640));
    await tester.tap(find.byKey(const Key('smart-add')));
    await tester.pumpAndSettle();
    final plan = find.byKey(const Key('smart-custom-plan'));
    await tester.ensureVisible(plan);
    await tester.pumpAndSettle();
    await tester.tap(plan);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plan-name')), findsOneWidget);
    expect(find.byKey(const Key('review-plan')).hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('smart-add-sheet')), findsNothing);
    expect(find.textContaining('BREAKFAST'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testNutriguide('the sheet lists logging and assistant actions', (
    tester,
  ) async {
    await pumpScreen(tester, host());
    expect(find.text('إضافة ذكية'), findsOneWidget);
    await tester.tap(find.byKey(const Key('smart-add')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('smart-add-sheet')), findsOneWidget);
    expect(find.text('سجّل بسرعة'), findsOneWidget);
    expect(find.text('بالذكاء'), findsOneWidget);
    expect(find.byKey(const Key('quick-water')), findsOneWidget);
    expect(find.byKey(const Key('quick-shopping')), findsNothing);
    for (final key in <String>[
      'smart-photo',
      'smart-scan',
      'smart-voice',
      'smart-ask',
      'smart-reading',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget);
    }
    expect(find.text('صوّر طبقك'), findsOneWidget);
    expect(find.text('قريبًا'), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const Key('smart-reading')),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('smart-add-sheet')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.byKey(const Key('smart-reading')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('smart-add-sheet')), findsNothing);
    expect(find.byKey(const Key('reading-sheet')), findsOneWidget);
  });

  testNutriguide('scan opens the scanner; a long press opens the sheet', (
    tester,
  ) async {
    await pumpScreen(tester, host());
    await tester.longPress(find.byKey(const Key('smart-add')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('smart-add-sheet')), findsOneWidget);
    await tester.tap(find.byKey(const Key('smart-scan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('camera-rationale')), findsOneWidget);
  });

  for (final locale in const <Locale>[Locale('ar'), Locale('en')]) {
    for (final dark in [false, true]) {
      testNutriguide(
        'the sheet fits a small phone (${locale.languageCode}, dark=$dark)',
        (tester) async {
          await pumpScreen(
            tester,
            host(),
            locale: locale,
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            logicalSize: const Size(320, 640),
          );
          await tester.tap(find.byKey(const Key('smart-add')));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.byKey(const Key('smart-reading')),
            200,
            scrollable: find
                .descendant(
                  of: find.byKey(const Key('smart-add-sheet')),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
