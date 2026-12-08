import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/l10n/app_localizations.dart';
import 'package:nutriguide/core/theme/app_theme.dart';
import 'package:nutriguide/features/water/data/water_providers.dart';
import 'package:nutriguide/features/water/data/water_repository.dart';
import 'package:nutriguide/features/water/domain/water.dart';
import 'package:nutriguide/features/water/presentation/water_quick_add.dart';
import 'package:nutriguide/features/water/presentation/water_screen.dart';

import '../../support/pump_app.dart';
import '../../support/pump_screen.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    _WaterRepository repository, {
    String locale = 'en',
    bool dark = false,
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [waterRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: const Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.all(24),
                child: WaterQuickAddButton(key: Key('quick-water-test')),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openPicker(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('quick-water-test')));
    await tester.pumpAndSettle();
  }

  testWidgets('tap chooses an explicit amount and logs 330 ml once', (
    tester,
  ) async {
    final repository = _WaterRepository();
    await pump(tester, repository);
    await openPicker(tester);
    expect(repository.amounts, isEmpty);
    for (final amount in <int>[100, 250, 330, 500]) {
      expect(find.byKey(Key('water-add-$amount')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('water-add-330')));
    await tester.pumpAndSettle();
    expect(repository.amounts, <int>[330]);
    expect(find.byKey(const Key('water-amount-sheet')), findsNothing);
  });

  testWidgets(
    'a pending save disables all amounts and prevents duplicate logs',
    (tester) async {
      final completion = Completer<void>();
      final repository = _WaterRepository()..completion = completion;
      await pump(tester, repository);
      await openPicker(tester);
      await tester.tap(find.byKey(const Key('water-add-250')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('water-add-250')));
      await tester.tap(find.byKey(const Key('water-add-500')));
      expect(repository.attempts, 1);
      expect(find.byKey(const Key('water-amount-sheet')), findsOneWidget);
      completion.complete();
      await tester.pumpAndSettle();
      expect(repository.amounts, <int>[250]);
    },
  );

  testWidgets('dismissing the amount picker records nothing', (tester) async {
    final repository = _WaterRepository();
    await pump(tester, repository);
    await openPicker(tester);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(repository.amounts, isEmpty);
    expect(find.byKey(const Key('water-amount-sheet')), findsNothing);
  });

  testWidgets('hold, slide and release records the hovered amount only once', (
    tester,
  ) async {
    final repository = _WaterRepository();
    await pump(tester, repository);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('quick-water-test'))),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('water-drag-picker')), findsOneWidget);
    expect(repository.amounts, isEmpty);
    await gesture.moveTo(
      tester.getCenter(find.byKey(const Key('water-drag-500'))),
    );
    await tester.pump();
    expect(repository.amounts, isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repository.amounts, <int>[500]);
    expect(find.byKey(const Key('water-drag-picker')), findsNothing);
    expect(find.byKey(const Key('water-amount-sheet')), findsNothing);
  });

  testWidgets(
    'release outside the choices or pointer cancellation saves nothing',
    (tester) async {
      final repository = _WaterRepository();
      await pump(tester, repository);
      final button = find.byKey(const Key('quick-water-test'));
      var gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const Key('water-drag-picker')), findsOneWidget);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(repository.amounts, isEmpty);
      gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveTo(
        tester.getCenter(find.byKey(const Key('water-drag-100'))),
      );
      await tester.pump();
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(repository.amounts, isEmpty);
      expect(find.byKey(const Key('water-drag-picker')), findsNothing);
    },
  );

  testWidgets('failed save stays open and permits an explicit retry', (
    tester,
  ) async {
    final repository = _WaterRepository()
      ..failure = const WaterException('VALIDATION_ERROR');
    await pump(tester, repository);
    await openPicker(tester);
    await tester.tap(find.byKey(const Key('water-add-100')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('water-amount-sheet')), findsOneWidget);
    expect(repository.amounts, isEmpty);
    expect(
      find.text('The amount must be between 50 and 1000 ml'),
      findsOneWidget,
    );
    repository.failure = null;
    await tester.tap(find.byKey(const Key('water-add-100')));
    await tester.pumpAndSettle();
    expect(repository.amounts, <int>[100]);
    expect(find.byKey(const Key('water-amount-sheet')), findsNothing);
  });

  testWidgets('custom amount respects 50 ml steps and the 50–1000 ml limits', (
    tester,
  ) async {
    final repository = _WaterRepository();
    await pump(tester, repository);
    await openPicker(tester);
    await tester.tap(find.byKey(const Key('water-custom')));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const Key('water-custom-minus')));
      await tester.pump();
    }
    expect(find.text('50 ml'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('water-custom-minus')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('water-custom-plus')));
    await tester.pump();
    expect(find.byKey(const Key('water-custom-value')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('water-custom-value'))).data,
      '100 ml',
    );
    for (var i = 0; i < 18; i++) {
      await tester.tap(find.byKey(const Key('water-custom-plus')));
      await tester.pump();
    }
    expect(
      tester.widget<Text>(find.byKey(const Key('water-custom-value'))).data,
      '1,000 ml',
    );
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('water-custom-plus')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('water-custom-add')));
    await tester.pumpAndSettle();
    expect(repository.amounts, <int>[1000]);
    expect(find.byKey(const Key('water-custom-sheet')), findsNothing);
    expect(find.byKey(const Key('water-amount-sheet')), findsNothing);
  });

  for (final locale in <String>['ar', 'en']) {
    for (final dark in <bool>[false, true]) {
      testWidgets('picker fits 320x640, $locale, dark=$dark, 130% text', (
        tester,
      ) async {
        final repository = _WaterRepository();
        await pump(tester, repository, locale: locale, dark: dark, scale: 1.3);
        final semantics = tester.ensureSemantics();
        try {
          expect(
            tester.getSemantics(find.byKey(const Key('quick-water-test'))),
            isSemantics(
              label: locale == 'ar' ? 'سجّل ماء' : 'Log water',
              hint: locale == 'ar'
                  ? 'اضغط لاختيار كمية، أو اضغط مطولًا واسحب ثم ارفع إصبعك للتسجيل.'
                  : 'Tap to choose an amount, or hold, slide and release to log.',
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              hasTapAction: true,
              hasLongPressAction: true,
            ),
          );
        } finally {
          semantics.dispose();
        }
        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(const Key('quick-water-test'))),
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byKey(const Key('water-drag-picker')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(repository.amounts, isEmpty);
        await openPicker(tester);
        await tester.ensureVisible(find.byKey(const Key('water-custom')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const Key('water-custom')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final clinician in <bool>[false, true]) {
    testNutriguide('a missing goal stays unknown; clinician=$clinician', (
      tester,
    ) async {
      final repository = _WaterRepository();
      await pumpScreen(
        tester,
        const WaterScreen(),
        logicalSize: const Size(320, 640),
        overrides: [
          waterRepositoryProvider.overrideWithValue(repository),
          todayWaterProvider.overrideWithValue(
            WaterView(
              totalMl: 750,
              entries: const <WaterEntry>[],
              provisional: false,
              requiresClinician: clinician,
            ),
          ),
        ],
      );
      expect(find.byKey(const Key('water-sessions')), findsNothing);
      expect(find.byKey(const Key('water-remaining')), findsNothing);
      expect(repository.goals, isEmpty);
      if (clinician) {
        expect(find.byKey(const Key('water-clinician-card')), findsOneWidget);
        expect(find.byKey(const Key('water-bottle-card')), findsNothing);
        expect(find.byKey(const Key('water-quick-add')), findsNothing);
      } else {
        expect(find.byKey(const Key('water-set-goal')), findsOneWidget);
        expect(find.byKey(const Key('water-quick-add')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}

class _WaterRepository implements WaterRepository {
  final amounts = <int>[];
  final goals = <int>[];
  var attempts = 0;
  Completer<void>? completion;
  WaterException? failure;

  @override
  Future<void> add(int amountMl) async {
    attempts++;
    if (failure case final error?) throw error;
    await completion?.future;
    amounts.add(amountMl);
  }

  @override
  Future<void> refresh(DateTime date) async {}

  @override
  Future<void> remove(String clientUuid) async {}

  @override
  Future<void> setGoal(int goalMl) async => goals.add(goalMl);

  @override
  Stream<List<WaterEntry>> watchDate(String date) =>
      Stream<List<WaterEntry>>.value(const <WaterEntry>[]);
}
