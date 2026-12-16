import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nutriguide/core/db/app_database.dart' hide PlanItem;
import 'package:nutriguide/core/ui/emoji.dart';
import 'package:nutriguide/features/auth/domain/account_info.dart';
import 'package:nutriguide/features/auth/domain/session.dart';
import 'package:nutriguide/features/lessons/domain/lesson.dart';
import 'package:nutriguide/features/lessons/presentation/lesson_today_card.dart';
import 'package:nutriguide/features/plan/data/plan_providers.dart';
import 'package:nutriguide/features/plan/data/user_context.dart';
import 'package:nutriguide/features/plan/domain/cached_user.dart';
import 'package:nutriguide/features/plan/domain/plan.dart';
import 'package:nutriguide/features/plan/domain/week_generator.dart';
import 'package:nutriguide/features/shopping/data/shopping_providers.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/plan_samples.dart';
import '../../support/pump_app.dart';

void main() {
  final clock = DateTime(2026, 10, 24, 10, 30);

  Future<AppDatabase> seeded() async {
    final database = AppDatabase(NativeDatabase.memory());
    final now = DateTime.utc(2026, 10, 24);
    await database
        .into(database.plans)
        .insert(
          PlansCompanion.insert(
            planDate: '2026-10-24',
            planId: 1,
            algorithmVersion: 'cp-sat',
            createdAt: now,
            kcal: 1800,
            proteinG: 90,
            carbG: 180,
            fatG: 60,
            fiberG: 30,
            totalsKcal: const Value(1750),
            kcalWithin10pct: true,
            fetchedAt: now,
          ),
        );
    await database
        .into(database.plans)
        .insert(
          PlansCompanion.insert(
            planDate: '2026-10-25',
            planId: 2,
            algorithmVersion: 'cp-sat',
            createdAt: now,
            kcal: 1800,
            proteinG: 90,
            carbG: 180,
            fatG: 60,
            fiberG: 30,
            totalsKcal: const Value(1600),
            kcalWithin10pct: false,
            fetchedAt: now,
          ),
        );
    await database
        .into(database.planItems)
        .insert(
          PlanItemsCompanion.insert(
            planItemId: const Value(1),
            planDate: '2026-10-24',
            position: 0,
            slot: 'BREAKFAST',
            mealId: 10,
            mealName: 'فول',
            servingsMultiplier: 1,
            grams: 250,
            kcal: 400,
            proteinG: 20,
            carbG: 30,
            fatG: 10,
            reasonCodes: '["HIGH_PROTEIN","FITS_KCAL_TARGET"]',
            wasSwapped: false,
            logged: false,
          ),
        );
    await database
        .into(database.planItems)
        .insert(
          PlanItemsCompanion.insert(
            planItemId: const Value(2),
            planDate: '2026-10-25',
            position: 0,
            slot: 'LUNCH',
            mealId: 11,
            mealName: 'عدس',
            servingsMultiplier: 1,
            grams: 300,
            kcal: 500,
            proteinG: 25,
            carbG: 40,
            fatG: 12,
            reasonCodes: '[]',
            wasSwapped: false,
            logged: false,
          ),
        );
    await database
        .into(database.mealWindows)
        .insert(
          MealWindowsCompanion.insert(
            windowDate: '2026-10-24',
            slot: 'BREAKFAST',
            start: '08:00',
            end: '12:00',
          ),
        );
    await database
        .into(database.daySummaries)
        .insert(
          DaySummariesCompanion.insert(
            summaryDate: '2026-10-24',
            planItemsTotal: 1,
            planItemsConsumed: 0,
            totalMl: 0,
            goalMl: const Value(2000),
            requiresClinician: false,
            fetchedAt: now,
          ),
        );
    await database
        .into(database.meals)
        .insert(
          MealsCompanion.insert(
            lang: 'ar',
            mealId: 10,
            name: 'فول',
            searchKey: 'فول',
            servingGrams: 250,
            servings: 1,
            totalGrams: 250,
            kcal: 400,
            proteinG: 20,
            carbG: 30,
            fatG: 10,
            source: 'test',
            datasetVersion: 'v',
          ),
        );
    return database;
  }

  List<Override> clockOverride() {
    return <Override>[planClockProvider.overrideWithValue(() => clock)];
  }

  Finder verticalScroll(String screenKey) {
    return find.descendant(
      of: find.byKey(Key(screenKey)),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      ),
    );
  }

  Future<void> reveal(WidgetTester tester, String screenKey, Finder target) {
    return tester.scrollUntilVisible(
      target,
      240,
      scrollable: verticalScroll(screenKey),
    );
  }

  Future<void> lift(WidgetTester tester, String screenKey) async {
    await tester.drag(verticalScroll(screenKey), const Offset(0, -220));
    await tester.pumpAndSettle();
  }

  testNutriguide('shell tabs and back from another tab return to today', (
    tester,
  ) async {
    await pumpNutriguide(tester, auth: _signedIn(), extra: clockOverride());
    expect(find.byKey(const Key('today-screen')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tab-plan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plan-screen')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tab-progress')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tab-water')), findsNothing);
    expect(find.byKey(const Key('smart-add')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tab-me')));
    await tester.pumpAndSettle();
    // V4: the account screen is longer; scroll to the favourites row.
    await tester.scrollUntilVisible(
      find.text('وجباتي المفضلة'),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('account-screen')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('وجباتي المفضلة'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('today-screen')), findsOneWidget);
  });

  testNutriguide(
    'today with a plan shows the calorie card, now card and chips',
    (tester) async {
      final database = await seeded();
      addTearDown(database.close);
      await pumpNutriguide(
        tester,
        auth: _signedIn(),
        database: database,
        extra: clockOverride(),
      );
      expect(find.byKey(const Key('calorie-card')), findsOneWidget);
      await reveal(tester, 'today-screen', find.byKey(const Key('now-card')));
      expect(find.byKey(const Key('now-card')), findsOneWidget);
      await reveal(
        tester,
        'today-screen',
        find.byKey(const Key('today-timeline')),
      );
      expect(find.byKey(const Key('today-timeline')), findsOneWidget);
      expect(find.text('غنية بالبروتين'), findsWidgets);
      expect(find.text('فول'), findsWidgets);
    },
  );

  testNutriguide(
    'Today keeps the meal and water actions without the daily lesson card',
    (tester) async {
      final database = await seeded();
      addTearDown(database.close);
      await pumpNutriguide(
        tester,
        auth: _signedIn(),
        database: database,
        logicalSize: const Size(390, 1600),
        extra: clockOverride(),
        lessonToday: const LessonToday(
          reason: 'TODAY',
          lesson: Lesson(
            id: 'available-lesson',
            track: 'GENERAL',
            title: 'درس تجريبي موجود',
            cards: <LessonCard>[
              LessonCard(text: 'شرح الدرس', icon: 'light-bulb'),
            ],
            takeaway: 'خلاصة الدرس',
            quiz: LessonQuiz(
              question: 'سؤال تجريبي',
              options: <String>['أ', 'ب'],
              correct: 0,
              explain: 'شرح الإجابة',
            ),
            task: LessonTask(type: LessonTaskType.waterGoal, done: false),
            sourceName: 'Test fixture',
            sourceUrl: 'https://example.com/lesson',
            completed: false,
          ),
        ),
      );
      expect(find.byKey(const Key('now-card')), findsOneWidget);
      await reveal(tester, 'today-screen', find.byKey(const Key('water-card')));
      expect(find.byKey(const Key('water-card')), findsOneWidget);
      expect(find.byKey(const Key('today-water-add')), findsOneWidget);
      expect(find.byKey(const Key('today-water-history')), findsOneWidget);
      expect(find.byType(LessonTodayCard), findsNothing);
      expect(find.byKey(const Key('lesson-today')), findsNothing);
      expect(find.text('مهمة اليوم'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testNutriguide(
    'after today ends the next planned meal includes its date and time',
    (tester) async {
      final database = await seeded();
      addTearDown(database.close);
      await database
          .into(database.mealWindows)
          .insert(
            MealWindowsCompanion.insert(
              windowDate: '2026-10-25',
              slot: 'LUNCH',
              start: '13:00',
              end: '14:00',
            ),
          );
      await pumpNutriguide(
        tester,
        auth: _signedIn(),
        database: database,
        logicalSize: const Size(320, 640),
        extra: <Override>[
          planClockProvider.overrideWithValue(() => DateTime(2026, 10, 24, 23)),
        ],
      );
      final card = find.byKey(const Key('upcoming-card'));
      await reveal(tester, 'today-screen', card);
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('عدس')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.textContaining('25')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.textContaining('13:00')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('today-eat-current')), findsNothing);
      await (database.update(
        database.mealWindows,
      )..where((row) => row.windowDate.equals('2026-10-25'))).write(
        const MealWindowsCompanion(start: Value('15:00'), end: Value('16:00')),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: card, matching: find.textContaining('15:00')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testNutriguide('the next meal is visible even without a plan for today', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    await (database.delete(
      database.planItems,
    )..where((row) => row.planDate.equals('2026-10-24'))).go();
    await (database.delete(
      database.plans,
    )..where((row) => row.planDate.equals('2026-10-24'))).go();
    await database
        .into(database.mealWindows)
        .insert(
          MealWindowsCompanion.insert(
            windowDate: '2026-10-25',
            slot: 'LUNCH',
            start: '13:00',
            end: '14:00',
          ),
        );
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      logicalSize: const Size(320, 640),
      extra: clockOverride(),
    );
    final card = find.byKey(const Key('upcoming-card'));
    await reveal(tester, 'today-screen', card);
    expect(
      find.descendant(of: card, matching: find.text('عدس')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('13:00')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('today-eat-current')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testNutriguide('a saved overnight window stays current after midnight', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    await (database.update(
      database.mealWindows,
    )..where((row) => row.windowDate.equals('2026-10-24'))).write(
      const MealWindowsCompanion(start: Value('23:30'), end: Value('00:30')),
    );
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      logicalSize: const Size(320, 640),
      extra: <Override>[
        planClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 25, 0, 10),
        ),
      ],
    );
    final card = find.byKey(const Key('now-card'));
    expect(
      find.descendant(of: card, matching: find.text('فول')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('today-eat-current')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('today-eat-current')).hitTestable(),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('today-swap-current')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testNutriguide('missing times do not hide a later saved meal schedule', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    final plan = await (database.select(
      database.plans,
    )..where((row) => row.planDate.equals('2026-10-25'))).getSingle();
    await database
        .into(database.plans)
        .insert(
          plan
              .toCompanion(true)
              .copyWith(
                planDate: const Value('2026-10-26'),
                planId: const Value(3),
              ),
        );
    final item = await (database.select(
      database.planItems,
    )..where((row) => row.planDate.equals('2026-10-25'))).getSingle();
    await database
        .into(database.planItems)
        .insert(
          item
              .toCompanion(true)
              .copyWith(
                planDate: const Value('2026-10-26'),
                planItemId: const Value(3),
                mealName: const Value('حمص'),
              ),
        );
    await database
        .into(database.mealWindows)
        .insert(
          MealWindowsCompanion.insert(
            windowDate: '2026-10-26',
            slot: 'LUNCH',
            start: '13:00',
            end: '14:00',
          ),
        );
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      extra: <Override>[
        planClockProvider.overrideWithValue(() => DateTime(2026, 10, 24, 23)),
      ],
    );
    final card = find.byKey(const Key('upcoming-card'));
    await reveal(tester, 'today-screen', card);
    expect(
      find.descendant(of: card, matching: find.text('حمص')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('26')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testNutriguide('the upcoming card becomes current as its time arrives', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    var now = DateTime(2026, 10, 24, 7, 30);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      logicalSize: const Size(320, 640),
      extra: <Override>[planClockProvider.overrideWithValue(() => now)],
    );
    await reveal(
      tester,
      'today-screen',
      find.byKey(const Key('upcoming-card')),
    );
    expect(find.byKey(const Key('upcoming-card')), findsOneWidget);
    expect(find.byKey(const Key('today-eat-current')), findsNothing);
    now = DateTime(2026, 10, 24, 8, 1);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('now-card')), findsOneWidget);
    expect(find.byKey(const Key('today-eat-current')), findsOneWidget);
    expect(find.byKey(const Key('today-swap-current')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testNutriguide('today current meal opens the existing alternatives sheet', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      planApi: _SwapApi(),
      extra: clockOverride(),
    );
    final swap = find.byKey(const Key('today-swap-current'));
    await reveal(tester, 'today-screen', swap);
    await tester.ensureVisible(swap);
    await tester.pumpAndSettle();

    expect(swap.hitTestable(), findsOneWidget);

    await tester.tap(swap);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('swap-sheet')), findsOneWidget);
    expect(find.text('شوربة'), findsOneWidget);
  });

  testNutriguide('today without a plan shows the build card', (tester) async {
    await pumpNutriguide(tester, auth: _signedIn(), extra: clockOverride());
    expect(find.text('لم تُبنَ خطة اليوم بعد'), findsOneWidget);
    expect(find.byKey(const Key('build-week')), findsOneWidget);
  });

  testNutriguide('general mode today hides the plan and shows healthy meals', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      extra: clockOverride(),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const Key('today-screen'))),
    );
    container
        .read(userContextProvider.notifier)
        .replace(
          const CachedUser(
            eligible: false,
            goalType: 'MAINTAIN',
            conditions: <String>['DIABETES_T2'],
            allergenCodes: <String>[],
            hasDislike: false,
          ),
        );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('general-card')), findsOneWidget);
    await reveal(tester, 'today-screen', find.text('وجبات صحية لتجربتها'));
    expect(find.text('وجبات صحية لتجربتها'), findsOneWidget);
    expect(find.byKey(const Key('build-week')), findsNothing);
    await tester.tap(find.byKey(const Key('tab-plan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('general-plan-tip')), findsOneWidget);
  });

  testNutriguide('showcase follows the real build: live day, wait, dishes', (
    tester,
  ) async {
    final events = StreamController<WeekEvent>();
    addTearDown(events.close);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      extra: <Override>[
        ...clockOverride(),
        weekGeneratorProvider.overrideWith((ref) => _Scripted(events.stream)),
      ],
    );
    await tester.tap(find.byKey(const Key('build-week')));
    await tester.pump();

    events.add(WeekDateStarted(clock));
    await tester.pump();
    expect(find.text('نبني اليوم 1 من 7'), findsOneWidget);
    // The wait line counts the real request from its start.
    expect(find.byKey(const Key('gen-wait')), findsOneWidget);
    expect(
      find.text('المحسّن يجرب آلاف التركيبات حتى تتحقق كل حدودك'),
      findsNothing,
    );

    await tester.pump(const Duration(seconds: 7));
    expect(
      find.text('المحسّن يجرب آلاف التركيبات حتى تتحقق كل حدودك'),
      findsOneWidget,
    );

    events.add(
      WeekDateDone(
        sampleDay(
          planDate: '2026-10-24',
          stats: sampleStats(),
          items: <PlanItem>[
            sampleItem(mealName: 'صدر دجاج مشوي مع برغل', slot: 'LUNCH'),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    // A day fresh from the server has no catalog icon: the dish name gives
    // the emoji, not a plain plate.
    expect(
      find.byWidgetPredicate((w) => w is Emoji && w.name == 'poultry-leg'),
      findsWidgets,
    );
    expect(find.byKey(const Key('gen-start-early')), findsOneWidget);
  });

  testNutriguide('showcase steps and a partial week', (tester) async {
    final events = StreamController<WeekEvent>();
    addTearDown(events.close);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      extra: <Override>[
        ...clockOverride(),
        weekGeneratorProvider.overrideWith((ref) => _Scripted(events.stream)),
      ],
    );
    await tester.tap(find.byKey(const Key('build-week')));
    await tester.pump();
    expect(find.text('نبني خطتك الآن'), findsOneWidget);
    expect(find.text('سعرة يوميًا'), findsOneWidget);

    events.add(WeekDateStarted(clock));
    await tester.pump();
    expect(find.text('وجبة في المطبخ'), findsOneWidget);

    events.add(
      WeekDateDone(sampleDay(planDate: '2026-10-24', stats: sampleStats())),
    );
    await tester.pump();
    final lrm = String.fromCharCode(0x200E);
    expect(find.text('السعرات ضمن $lrm±10%$lrm'), findsOneWidget);

    events.add(WeekDateStarted(clock.add(const Duration(days: 1))));
    await tester.pump();
    expect(find.byKey(const Key('gen-day-24')), findsOneWidget);

    events.add(
      WeekFinished(
        built: 6,
        failedDates: <DateTime>[clock.add(const Duration(days: 2))],
        stopped: false,
      ),
    );
    await tester.pump();
    // The finished state lands after that frame; one more frame shows it.
    await tester.pump();
    expect(find.text('بنينا 6 من 7 أيام'), findsOneWidget);
  });

  testNutriguide('plan tab switches days and describes the chart', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      extra: clockOverride(),
    );
    await tester.tap(find.byKey(const Key('tab-plan')));
    await tester.pumpAndSettle();
    await reveal(tester, 'plan-screen', find.text('فول'));
    expect(find.text('فول'), findsWidgets);
    final kcal = NumberFormat.decimalPatternDigits(
      locale: 'ar',
      decimalDigits: 0,
    ).format(1750);
    expect(
      tester.getSemantics(find.byKey(const Key('plan-chart'))).label,
      contains(kcal),
    );
    await tester.tap(find.byKey(const Key('plan-day-2026-10-25')));
    await tester.pumpAndSettle();
    expect(find.text('عدس'), findsOneWidget);
  });

  testNutriguide('plan item details show the plan header and the swap sheet', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      planApi: _SwapApi(),
      extra: clockOverride(),
    );
    await tester.tap(find.byKey(const Key('tab-plan')));
    await tester.pumpAndSettle();
    await reveal(tester, 'plan-screen', find.byKey(const Key('plan-row-1')));
    await lift(tester, 'plan-screen');
    await tester.tap(find.byKey(const Key('plan-row-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plan-item-header')), findsOneWidget);
    expect(find.textContaining('كميتك'), findsOneWidget);
    expect(find.text('لماذا اخترناها لك؟'), findsOneWidget);
    // One serving: one donut, no repeated per-serving block (#315).
    expect(find.byKey(const Key('per-serving-facts')), findsNothing);
    await tester.tap(find.byKey(const Key('swap-button')));
    await tester.pumpAndSettle();
    expect(find.text('بدائل تناسب خطتك'), findsOneWidget);
    expect(find.text('شوربة'), findsOneWidget);
    expect(find.textContaining('+'), findsWidgets);
  });

  testNutriguide('the meal icon flies from the plan row to the item screen', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      extra: clockOverride(),
    );
    await tester.tap(find.byKey(const Key('tab-plan')));
    await tester.pumpAndSettle();
    final row = find.byKey(const Key('plan-row-1'));
    expect(
      find.descendant(of: row, matching: find.byType(Hero)),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Hero>(find.descendant(of: row, matching: find.byType(Hero)))
          .tag,
      'meal-item-1',
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    // The item screen carries the same tag, so the icon flies between them
    // (the harness runs with reduced motion, so there is no flight here).
    final image = find.byKey(const Key('plan-item-image'));
    expect(image, findsOneWidget);
    expect(
      tester
          .widget<Hero>(find.descendant(of: image, matching: find.byType(Hero)))
          .tag,
      'meal-item-1',
    );
  });

  testNutriguide('shopping scopes share ticks, group by food and undo', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    final now = DateTime.utc(2026, 10, 24);
    for (final key in <String>[
      '2026-10-24_2026-10-30',
      '2026-10-24_2026-10-24',
    ]) {
      await database
          .into(database.shoppingLists)
          .insert(ShoppingListsCompanion.insert(rangeKey: key, fetchedAt: now));
      await database
          .into(database.shoppingItems)
          .insert(
            ShoppingItemsCompanion.insert(
              rangeKey: key,
              ingredientId: 21,
              name: 'فول مدمس',
              grams: 200,
              meals: 1,
              checked: false,
              categoryCode: const Value('1600'),
              category: const Value('البقوليات'),
            ),
          );
    }
    await database
        .into(database.shoppingItems)
        .insert(
          ShoppingItemsCompanion.insert(
            rangeKey: '2026-10-24_2026-10-30',
            ingredientId: 5,
            name: 'حليب',
            grams: 500,
            meals: 2,
            checked: false,
            categoryCode: const Value('0100'),
            category: const Value('الألبان والبيض'),
          ),
        );
    for (final (position, id, name, grams, optional)
        in <(int, int, String, double, bool)>[
          (1, 21, 'فول مدمس', 200, false),
          (2, 7, 'ماء', 100, false),
          (3, 8, 'زيت زيتون', 10, true),
        ]) {
      await database
          .into(database.mealIngredients)
          .insert(
            MealIngredientsCompanion.insert(
              lang: 'ar',
              mealId: 10,
              position: position,
              ingredientId: id,
              name: name,
              gramsPerServing: grams,
              isOptional: optional,
            ),
          );
    }
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      extra: clockOverride(),
    );
    await tester.tap(find.byKey(const Key('tab-plan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan-shopping')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop-group-0100')), findsOneWidget);
    expect(find.byKey(const Key('shop-group-1600')), findsOneWidget);
    expect(find.text('البقوليات'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('shop-group-0100'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('shop-group-1600'))).dy),
    );

    await tester.tap(find.byKey(const Key('shop-item-21')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop-item-21')), findsNothing);
    expect(find.byKey(const Key('shop-undo-bar')), findsOneWidget);
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop-item-21')), findsOneWidget);
    expect(find.byKey(const Key('shop-bought')), findsNothing);

    await tester.tap(find.byKey(const Key('shop-item-21')));
    await tester.pumpAndSettle();
    Finder scope(String label) => find.descendant(
      of: find.byKey(const Key('shop-scope')),
      matching: find.text(label),
    );
    await tester.tap(scope('اليوم'));
    await tester.pumpAndSettle();
    // Today's list has only the beans, already ticked in the week list.
    expect(find.byKey(const Key('shop-item-21')), findsNothing);
    expect(find.byKey(const Key('shop-item-5')), findsNothing);
    expect(find.byKey(const Key('shop-all-bought')), findsOneWidget);
    expect(find.byKey(const Key('shop-bought')), findsOneWidget);

    await tester.tap(scope('الوجبة الحالية'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop-meal')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('shop-meal')),
        matching: find.text('فول'),
      ),
      findsOneWidget,
    );
    ScaffoldMessenger.of(
      tester.element(find.byKey(const Key('shopping-screen'))),
    ).removeCurrentSnackBar();
    // The list builds lazily: scroll the toggle into view.
    await tester.scrollUntilVisible(
      find.byKey(const Key('shop-bought-toggle')),
      120,
      scrollable: verticalScroll('shopping-screen'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shop-bought-toggle')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('shop-bought-21')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop-bought-21')), findsOneWidget);
    // Tap water and optional ingredients are not on the meal list.
    expect(find.byKey(const Key('shop-item-7')), findsNothing);
    expect(find.byKey(const Key('shop-bought-7')), findsNothing);
    expect(find.byKey(const Key('shop-item-8')), findsNothing);
    // Unticking from the meal list unticks it everywhere.
    await tester.tap(find.byKey(const Key('shop-bought-21')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop-item-21')), findsOneWidget);
    await tester.tap(scope('الخطة كاملة'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop-item-21')), findsOneWidget);
    expect(find.byKey(const Key('shop-bought')), findsNothing);
  });

  testNutriguide('shopping check survives leaving and share skips it', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final now = DateTime.utc(2026, 10, 24);
    await database
        .into(database.shoppingLists)
        .insert(
          ShoppingListsCompanion.insert(
            rangeKey: '2026-10-24_2026-10-30',
            fetchedAt: now,
          ),
        );
    await database
        .into(database.shoppingItems)
        .insert(
          ShoppingItemsCompanion.insert(
            rangeKey: '2026-10-24_2026-10-30',
            ingredientId: 1,
            name: 'طماطم',
            grams: 346,
            meals: 2,
            checked: false,
          ),
        );
    await database
        .into(database.shoppingItems)
        .insert(
          ShoppingItemsCompanion.insert(
            rangeKey: '2026-10-24_2026-10-30',
            ingredientId: 2,
            name: 'بصل',
            grams: 1200,
            meals: 1,
            checked: false,
          ),
        );
    // Tap water is cooking water, not something to buy (#315).
    await database
        .into(database.shoppingItems)
        .insert(
          ShoppingItemsCompanion.insert(
            rangeKey: '2026-10-24_2026-10-30',
            ingredientId: 3,
            name: 'ماء',
            grams: 900,
            meals: 3,
            checked: false,
          ),
        );
    final share = _RecordShare();
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      extra: <Override>[
        ...clockOverride(),
        textShareProvider.overrideWithValue(share),
      ],
    );
    await tester.tap(find.byKey(const Key('tab-plan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan-shopping')));
    await tester.pumpAndSettle();
    final grams = NumberFormat.decimalPatternDigits(
      locale: 'ar',
      decimalDigits: 0,
    ).format(350);
    final kilos = NumberFormat.decimalPatternDigits(
      locale: 'ar',
      decimalDigits: 1,
    ).format(1.2);
    expect(find.textContaining(grams), findsWidgets);
    expect(find.textContaining(kilos), findsWidgets);
    await tester.tap(find.byKey(const Key('shop-item-1')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan-shopping')));
    await tester.pumpAndSettle();
    // The ticked item stays ticked: it left the open list for «bought».
    expect(find.byKey(const Key('shop-item-1')), findsNothing);
    expect(find.byKey(const Key('shop-bought')), findsOneWidget);
    await tester.tap(find.byKey(const Key('shop-bought-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop-bought-1')), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('shop-bought-1'))),
      matchesSemantics(
        isChecked: true,
        hasCheckedState: true,
        hasTapAction: true,
        label: 'طماطم، ≈ $grams غ',
      ),
    );
    await tester.tap(find.byKey(const Key('shop-share')));
    await tester.pump();
    expect(share.last, isNotNull);
    expect(share.last!, contains('بصل'));
    expect(share.last!, isNot(contains('طماطم')));
    expect(share.last!, isNot(contains('ماء')));
    expect(find.byKey(const Key('shop-item-3')), findsNothing);
  });

  testNutriguide('english today and plan at text scale 1.3 do not overflow', (
    tester,
  ) async {
    final database = await seeded();
    addTearDown(database.close);
    await pumpNutriguide(
      tester,
      auth: _signedIn(),
      database: database,
      storedLocale: 'en',
      textScale: 1.3,
      logicalSize: const Size(390, 844),
      extra: clockOverride(),
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('today-screen')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tab-plan')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('plan-screen')), findsOneWidget);
  });
}

FakeAuthRepository _signedIn() {
  return FakeAuthRepository(
    restored: const SignedIn(
      account: AccountInfo(hasProfile: true, email: 'a@b.co'),
    ),
  );
}

class _Scripted extends WeekGenerator {
  _Scripted(this.events)
    : super(
        createDay: (DateTime date) async => throw StateError('unused'),
        isLogged: (DateTime date) async => false,
        storeDay: (DayPlan plan) async {},
      );

  final Stream<WeekEvent> events;

  @override
  Stream<WeekEvent> run({
    bool fromTomorrow = false,
    bool onlyMissing = false,
  }) => events;
}

class _SwapApi extends SilentPlanApi {
  @override
  Future<List<PlanAlternative>> alternatives(int planItemId) async {
    return const <PlanAlternative>[
      PlanAlternative(
        mealId: 20,
        name: 'شوربة',
        kcal: 445,
        kcalDelta: 45,
        servingsMultiplier: 1,
      ),
    ];
  }
}

class _RecordShare implements TextShare {
  String? last;

  @override
  Future<void> share(String text) async {
    last = text;
  }
}
