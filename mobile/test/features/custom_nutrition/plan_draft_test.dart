import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/api/manual/sync_models.dart';
import 'package:nutriguide/features/custom_nutrition/domain/plan_draft.dart';

void main() {
  test('review format preserves the schedule without guessing nutrients', () {
    final days = parsePlanDraft('08:00 | BREAKFAST | Oats\nSoup\n\nRice');
    expect(days, hasLength(2));
    final first = (days.first['items'] as List).first as Map;
    expect(first['clock_time'], '08:00');
    expect(first['slot'], 'BREAKFAST');
    expect(first['meal'], {'name': 'Oats', 'mode': 'NAME_ONLY'});
  });

  test('invalid schedule and missing names are not accepted', () {
    expect(() => parsePlanDraft('25:00 | LUNCH | Soup'), throwsFormatException);
    expect(() => parsePlanDraft(''), throwsFormatException);
    expect(() => privateMeal(''), throwsFormatException);
    expect(
      () => privateMeal('X', nutrients: {'kcal': double.nan}),
      throwsFormatException,
    );
  });

  test('custom log wire payload retains UUID and exact source', () {
    final op = CustomMealCreateOp(
      opId: 'one',
      clientUuid: 'two',
      customPlanItemId: 42,
      servings: 1.5,
      consumedAt: DateTime.utc(2026, 12, 16, 10),
    );
    final log = op.toJson()['log'] as Map;
    expect(log['kind'], 'CUSTOM');
    expect(log['client_uuid'], 'two');
    expect(log['custom_plan_item_id'], 42);
    expect(log['servings'], 1.5);
    expect(log.containsKey('meal'), isFalse);
  });

  test('manual zero differs from an absent value', () {
    final meal = privateMeal('Meal', nutrients: {'fat_g': 0});
    expect(meal['nutrients'], {'fat_g': 0});
    expect((meal['nutrients'] as Map).containsKey('kcal'), isFalse);
  });
}
