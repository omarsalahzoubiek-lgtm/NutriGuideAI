import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nutriguide/core/l10n/app_localizations.dart';
import 'package:nutriguide/core/theme/app_theme.dart';
import 'package:nutriguide/features/water/data/water_providers.dart';
import 'package:nutriguide/features/water/data/water_repository.dart';
import 'package:nutriguide/features/water/domain/water.dart';
import 'package:nutriguide/features/water/presentation/today_water_card.dart';

void main() {
  const regularWater = WaterView(
    totalMl: 350,
    goalMl: 2000,
    entries: <WaterEntry>[],
    provisional: false,
    requiresClinician: false,
  );

  Future<_WaterRepository> pump(
    WidgetTester tester, {
    WaterView water = regularWater,
    String locale = 'en',
    bool dark = false,
    double scale = 1,
    double topPadding = 80,
  }) async {
    final repository = _WaterRepository();
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(18, topPadding, 18, 18),
              child: TodayWaterCard(water: water),
            ),
          ),
        ),
        GoRoute(
          path: '/today/water',
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('water history page'))),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [waterRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp.router(
          routerConfig: router,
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
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  testWidgets('tapping the amount opens choices without opening history', (
    tester,
  ) async {
    final repository = await pump(tester);
    await tester.tap(find.byKey(const Key('today-water-total')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('water-amount-sheet')), findsOneWidget);
    expect(find.text('water history page'), findsNothing);
    for (final amount in <int>[100, 250, 330, 500]) {
      expect(find.byKey(Key('water-add-$amount')), findsOneWidget);
    }
    expect(find.byKey(const Key('water-custom')), findsOneWidget);
    expect(repository.amounts, isEmpty);
    await tester.tap(find.byKey(const Key('water-add-330')));
    await tester.pumpAndSettle();
    expect(repository.amounts, <int>[330]);
  });

  testWidgets('history is a separate action and never records water', (
    tester,
  ) async {
    final repository = await pump(tester);
    await tester.tap(find.byKey(const Key('today-water-history')));
    await tester.pumpAndSettle();
    expect(find.text('water history page'), findsOneWidget);
    expect(find.byKey(const Key('water-amount-sheet')), findsNothing);
    expect(repository.amounts, isEmpty);
  });

  testWidgets('hold and slide from the amount logs once on release', (
    tester,
  ) async {
    final repository = await pump(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('today-water-total'))),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('water-drag-picker')), findsOneWidget);
    await gesture.moveTo(
      tester.getCenter(find.byKey(const Key('water-drag-250'))),
    );
    await tester.pump();
    expect(repository.amounts, isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repository.amounts, <int>[250]);
    expect(find.byKey(const Key('water-drag-picker')), findsNothing);
  });

  testWidgets('holding still or cancelling the large surface logs nothing', (
    tester,
  ) async {
    final repository = await pump(tester);
    final area = find.byKey(const Key('today-water-add'));
    var gesture = await tester.startGesture(tester.getCenter(area));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('water-drag-picker')), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repository.amounts, isEmpty);
    gesture = await tester.startGesture(tester.getCenter(area));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(
      tester.getCenter(find.byKey(const Key('water-drag-500'))),
    );
    await tester.pump();
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(repository.amounts, isEmpty);
    expect(find.byKey(const Key('water-drag-picker')), findsNothing);
  });

  testWidgets('minor finger jitter inside an overlapping choice logs nothing', (
    tester,
  ) async {
    final repository = await pump(tester, topPadding: 220);
    final area = tester.getRect(find.byKey(const Key('today-water-add')));
    // At this position the picker is clamped to the viewport bottom, placing
    // its first option over the original touch within the large card.
    final origin = Offset(area.center.dx, 438);
    expect(area.contains(origin), isTrue);
    final gesture = await tester.startGesture(origin);
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      tester.getRect(find.byKey(const Key('water-drag-100'))).contains(origin),
      isTrue,
    );
    await gesture.moveTo(origin + const Offset(1, 1));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repository.amounts, isEmpty);
  });

  testWidgets('moving out after selecting a quantity cancels the gesture', (
    tester,
  ) async {
    final repository = await pump(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('today-water-total'))),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(
      tester.getCenter(find.byKey(const Key('water-drag-500'))),
    );
    await tester.pump();
    await gesture.moveTo(const Offset(5, 5));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repository.amounts, isEmpty);
    expect(find.byKey(const Key('water-drag-picker')), findsNothing);
  });

  for (final locale in <String>['ar', 'en']) {
    for (final dark in <bool>[false, true]) {
      testWidgets('card and picker fit 320px at 130% $locale dark=$dark', (
        tester,
      ) async {
        final repository = await pump(
          tester,
          locale: locale,
          dark: dark,
          scale: 1.3,
        );
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const Key('today-water-history')).hitTestable(),
          findsOneWidget,
        );
        final semantics = tester.ensureSemantics();
        try {
          final node = tester.getSemantics(
            find.byKey(const Key('today-water-add')),
          );
          expect(node.label, contains('350'));
          expect(node.label, contains('2,000'));
          expect(
            node.label,
            contains(locale == 'ar' ? 'سجّل ماء' : 'Log water'),
          );
          expect(
            node.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );
          expect(
            node.getSemanticsData().hasAction(SemanticsAction.longPress),
            isTrue,
          );
        } finally {
          semantics.dispose();
        }
        await tester.tap(find.byKey(const Key('today-water-total')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('water-amount-sheet')), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('water-custom')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(repository.amounts, isEmpty);
      });
    }
  }

  testWidgets('an unknown goal shows the total without inventing progress', (
    tester,
  ) async {
    await pump(
      tester,
      water: const WaterView(
        totalMl: 350,
        entries: <WaterEntry>[],
        provisional: false,
        requiresClinician: false,
      ),
    );
    expect(find.text('350 ml'), findsOneWidget);
    expect(find.byKey(const Key('today-water-progress')), findsNothing);
    expect(find.byKey(const Key('today-water-percent')), findsNothing);
    expect(find.byKey(const Key('today-water-add')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'missing clinician goal opens the existing setup without logging',
    (tester) async {
      final repository = await pump(
        tester,
        water: const WaterView(
          totalMl: 350,
          entries: <WaterEntry>[],
          provisional: false,
          requiresClinician: true,
        ),
      );
      expect(find.byKey(const Key('today-water-add')), findsNothing);
      expect(find.byKey(const Key('today-water-progress')), findsNothing);
      expect(find.byKey(const Key('today-water-percent')), findsNothing);
      expect(find.byKey(const Key('today-water-total')), findsNothing);
      await tester.tap(find.byKey(const Key('today-water-clinician-goal')));
      await tester.pumpAndSettle();
      expect(find.text('water history page'), findsOneWidget);
      expect(repository.amounts, isEmpty);
    },
  );
}

class _WaterRepository implements WaterRepository {
  final amounts = <int>[];

  @override
  Future<void> add(int amountMl) async => amounts.add(amountMl);

  @override
  Future<void> refresh(DateTime date) async {}

  @override
  Future<void> remove(String clientUuid) async {}

  @override
  Future<void> setGoal(int goalMl) async {}

  @override
  Stream<List<WaterEntry>> watchDate(String date) =>
      Stream.value(<WaterEntry>[]);
}
