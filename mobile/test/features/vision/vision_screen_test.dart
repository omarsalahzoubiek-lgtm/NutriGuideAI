import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/l10n/app_localizations.dart';
import 'package:nutriguide/core/theme/app_theme.dart';
import 'package:nutriguide/features/assistant/presentation/ai_consent_screen.dart';
import 'package:nutriguide/features/vision/data/vision_api.dart';
import 'package:nutriguide/features/vision/presentation/vision_screen.dart';

import '../../support/pump_app.dart';
import '../../support/pump_screen.dart';

class _FakeVision extends VisionApi {
  _FakeVision(this._meal) : super(Dio());

  final MealVision? _meal;

  @override
  Future<AiStatus> status() async {
    return const AiStatus(
      enabled: true,
      consent: true,
      ageOk: true,
      visionRemaining: 3,
    );
  }

  @override
  Future<MealVision> meal(Uint8List jpeg) async {
    final result = _meal;
    if (result == null) {
      throw const VisionException(
        'AI_QUOTA_EXCEEDED',
        detail: '2026-11-29T22:00:00Z',
      );
    }
    return result;
  }
}

MealVision _food() {
  return const MealVision(
    isFood: true,
    dishNameAr: 'شكشوكة',
    dishNameEn: 'shakshuka',
    confidence: 'high',
    items: <VisionItem>[
      VisionItem(
        nameEn: 'egg',
        nameAr: 'بيض',
        grams: 100,
        confidence: 'medium',
        ingredientId: 1,
        ingredientLabel: 'بيض',
      ),
    ],
    candidates: <VisionCandidate>[],
    nutrition: VisionNutrition(
      energyKcal: 200,
      proteinG: 12,
      carbsG: 8,
      fatG: 10,
    ),
    eligible: true,
    slot: 'LUNCH',
    model: 'gemini-3.8-flash',
  );
}

void main() {
  hintTests();
  testNutriguide('a food photo shows the editor and scales the total', (
    tester,
  ) async {
    final api = _FakeVision(_food());
    await pumpScreen(
      tester,
      VisionScreen(pick: () async => Uint8List.fromList(<int>[1, 2, 3])),
      overrides: <Override>[visionApiProvider.overrideWithValue(api)],
      logicalSize: const Size(320, 640),
    );
    await tester.pump();
    expect(find.byKey(const Key('vision-guide')), findsOneWidget);
    await tester.tap(find.byKey(const Key('vision-gallery')));
    await tester.pump();
    await tester.pump();
    expect(find.text('شكشوكة'), findsOneWidget);
    expect(find.text('فطور'), findsOneWidget);
    expect(find.text('غداء'), findsOneWidget);
    expect(find.text('عشاء'), findsOneWidget);
    expect(find.text('خفيفة'), findsOneWidget);
    expect(find.text('LUNCH'), findsNothing);
    expect(find.text('BREAKFAST'), findsNothing);
    expect(find.byKey(const Key('vision-kcal')), findsOneWidget);
    await tester.tap(find.byKey(const Key('vision-portion-large')));
    await tester.pump();
    expect(find.text('250 kcal'), findsOneWidget);
  });

  testNutriguide('a photo that is not food says so', (tester) async {
    final api = _FakeVision(
      const MealVision(
        isFood: false,
        dishNameAr: '',
        dishNameEn: '',
        confidence: 'high',
        items: <VisionItem>[],
        candidates: <VisionCandidate>[],
        nutrition: VisionNutrition(),
        eligible: true,
        slot: 'LUNCH',
        model: 'gemini-3.8-flash',
      ),
    );
    await pumpScreen(
      tester,
      VisionScreen(pick: () async => Uint8List.fromList(<int>[1])),
      overrides: <Override>[visionApiProvider.overrideWithValue(api)],
      locale: const Locale('en'),
      theme: AppTheme.dark(),
      logicalSize: const Size(320, 640),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('vision-gallery')));
    await tester.pump();
    await tester.pump();
    expect(find.text('This photo is not a plate of food'), findsOneWidget);
  });
}

Future<void> _pumpHints(WidgetTester tester, {required bool reduced}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child!,
        );
      },
      home: const Scaffold(body: VisionHints()),
    ),
  );
}

void hintTests() {
  testWidgets('hints rotate every 2.5 seconds', (tester) async {
    await _pumpHints(tester, reduced: false);
    expect(find.text('نتعرف على المكونات...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text('نقدّر الكميات...'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text('نطابقها مع وجباتنا...'), findsOneWidget);
  });

  testWidgets('reduced motion keeps the first hint', (tester) async {
    await _pumpHints(tester, reduced: true);
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text('نتعرف على المكونات...'), findsOneWidget);
    expect(find.text('نقدّر الكميات...'), findsNothing);
  });

  testWidgets('not now leaves without accepting', (tester) async {
    var accepted = false;
    var left = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AiConsentScreen(
            onAccept: () => accepted = true,
            onLater: () => left = true,
          ),
        ),
      ),
    );
    expect(find.textContaining('GroqCloud أو Google Gemini'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ai-consent-later')));
    expect(left, isTrue);
    expect(accepted, isFalse);
  });
}
