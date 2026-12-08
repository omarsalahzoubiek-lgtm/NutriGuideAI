import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/features/plan/domain/plan.dart';
import 'package:nutriguide/features/today/domain/focus_meal.dart';

import '../../support/plan_samples.dart';

void main() {
  const today = '2026-10-24';
  const tomorrow = '2026-10-25';
  final breakfast = sampleItem();
  final lunch = sampleItem(planItemId: 2, slot: 'LUNCH');
  final nextBreakfast = sampleItem(planItemId: 3, planDate: tomorrow);
  final plans = <DayPlan>[
    sampleDay(planDate: today, items: <PlanItem>[lunch, breakfast]),
    sampleDay(planDate: tomorrow, items: <PlanItem>[nextBreakfast]),
  ];
  const windows = <MealWindowSpan>[
    MealWindowSpan(date: today, slot: 'LUNCH', start: '13:00', end: '14:00'),
    MealWindowSpan(
      date: tomorrow,
      slot: 'BREAKFAST',
      start: '08:00',
      end: '09:00',
    ),
    MealWindowSpan(
      date: today,
      slot: 'BREAKFAST',
      start: '08:00',
      end: '09:00',
    ),
  ];
  FocusMeal? choose(DateTime now, {Set<int> logged = const <int>{}}) =>
      selectFocusMeal(
        plans: plans,
        windows: windows,
        now: now,
        isLogged: (item) => item.logged || logged.contains(item.planItemId),
      );

  test('next meal follows time rather than the stored item order', () {
    final result = choose(DateTime(2026, 10, 24, 7, 30))!;
    expect(result.item.planItemId, 1);
    expect(result.upcoming, isTrue);
    expect(result.startsAt, DateTime(2026, 10, 24, 8));
  });

  test('current meal wins and a logged meal advances to the next window', () {
    final now = DateTime(2026, 10, 24, 8, 30);
    expect(choose(now)!.upcoming, isFalse);
    expect(choose(now)!.progress(now), 0.5);
    final afterLog = choose(now, logged: <int>{1})!;
    expect(afterLog.item.planItemId, 2);
    expect(afterLog.upcoming, isTrue);
  });

  test('after the final window the next planned date is shown', () {
    final result = choose(DateTime(2026, 10, 24, 23))!;
    expect(result.plan.planDate, tomorrow);
    expect(result.startsAt, DateTime(2026, 10, 25, 8));
    expect(result.upcoming, isTrue);
  });

  test('a future date never becomes current because its clock matches', () {
    final result = choose(DateTime(2026, 10, 24, 8, 30), logged: <int>{1, 2})!;
    expect(result.item.planItemId, 3);
    expect(result.upcoming, isTrue);
  });

  test('a window can end after midnight on the following calendar date', () {
    final plan = sampleDay(planDate: today);
    final result = selectFocusMeal(
      plans: <DayPlan>[plan],
      windows: const <MealWindowSpan>[
        MealWindowSpan(
          date: today,
          slot: 'BREAKFAST',
          start: '23:30',
          end: '00:30',
        ),
      ],
      now: DateTime(2026, 10, 25),
      isLogged: (_) => false,
    )!;
    expect(result.upcoming, isFalse);
    expect(result.endsAt, DateTime(2026, 10, 25, 0, 30));
    expect(result.progress(DateTime(2026, 10, 25)), 0.5);
  });

  test('no schedule means no invented upcoming time', () {
    expect(
      selectFocusMeal(
        plans: plans,
        windows: const <MealWindowSpan>[],
        now: DateTime(2026, 10, 24),
        isLogged: (_) => false,
      ),
      isNull,
    );
  });
}
