import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/features/auth/domain/account_info.dart';
import 'package:nutriguide/features/auth/domain/session.dart';
import 'package:nutriguide/features/custom_nutrition/data/custom_nutrition_api.dart';
import 'package:nutriguide/features/logging/data/logging_providers.dart';
import 'package:nutriguide/features/logging/domain/logging.dart';
import 'package:nutriguide/features/plan/data/plan_providers.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_app.dart';

class _Api extends CustomNutritionApi {
  _Api(this.plan) : super(Dio());
  final Json plan;

  @override
  Future<Json?> day(String date) async => date == plan['date'] ? plan : null;

  double? recorded;

  @override
  Future<void> correct(int logId, double servings, String uuid) async {
    expect(logId, 100);
    recorded = servings;
  }
}

void main() {
  const date = '2026-12-16';
  final now = DateTime(2026, 12, 16, 12);
  final meal = {
    'id': 11,
    'meal': {'name': 'Soup'},
    'slot': 'LUNCH',
    'clock_time': '13:00',
    'servings': 1.5,
    'nutrients': {'kcal': 300},
  };
  final day = {
    'date': date,
    'name': 'Private',
    'source': 'USER',
    'completed': 1,
    'total': 2,
    'totals': {'kcal': 600},
    'items': [
      {...meal, 'log_id': 100, 'consumed_servings': 0.25},
      {
        ...meal,
        'id': 12,
        'meal': {'name': 'Salad'},
      },
    ],
  };
  LoggedMeal entry(String key, {int? id, String state = 'CONFIRMED'}) =>
      LoggedMeal(
        clientUuid: key,
        kind: 'CUSTOM',
        serverLogId: id,
        logDate: date,
        consumedAt: now,
        state: state,
        name: key,
        servingsConsumed: 0.25,
      );
  for (final lang in ['ar', 'en']) {
    testNutriguide(
      'private Today keeps one undo per planned meal and shows the corrected amount ($lang)',
      (t) async {
        final api = _Api(day);
        await pumpNutriguide(
          t,
          auth: FakeAuthRepository(
            restored: const SignedIn(
              account: AccountInfo(
                hasProfile: true,
                email: 'owner@example.com',
              ),
            ),
          ),
          logicalSize: const Size(320, 640),
          storedLocale: lang,
          customApi: api,
          extra: [
            planClockProvider.overrideWithValue(() => now),
            customPendingProvider.overrideWith(
              (ref) => Stream.value({12: 'pending'}),
            ),
            todayLogsProvider.overrideWithValue([
              entry('confirmed', id: 100),
              entry('pending', state: 'PENDING'),
              entry('extra', id: 101),
              entry('rejected', state: 'REJECTED'),
            ]),
          ],
        );
        final scroll = find
            .descendant(
              of: find.byKey(const Key('today-screen')),
              matching: find.byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              ),
            )
            .first;
        final recorded = find.byKey(const Key('consumed-11'));
        await t.scrollUntilVisible(recorded, 160, scrollable: scroll);
        expect(t.widget<Text>(recorded).data, contains('0.25'));
        final correct = find.text(
          lang == 'ar' ? 'تصحيح الحصة' : 'Correct portion',
        );
        await t.ensureVisible(correct);
        await t.pumpAndSettle();
        await t.tap(correct);
        await t.pumpAndSettle();
        expect(find.byType(LinearProgressIndicator), findsNothing);
        await t.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextButton),
          ),
        );
        await t.pumpAndSettle();
        expect(api.recorded, isNull);
        await t.tap(correct);
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextFormField), '٠٫٧٥');
        await t.pump();
        await t.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(FilledButton),
          ),
        );
        await t.pumpAndSettle();
        expect(api.recorded, 0.75);
        await t.scrollUntilVisible(
          find.byKey(const Key('extra-extra')),
          160,
          scrollable: scroll,
        );
        await t.pumpAndSettle();
        expect(find.byKey(const Key('extra-confirmed')), findsNothing);
        expect(find.byKey(const Key('extra-pending')), findsNothing);
        expect(find.byKey(const Key('extra-rejected')), findsOneWidget);
        expect(find.textContaining('0.25'), findsWidgets);
        expect(t.takeException(), isNull);
      },
    );
  }
}
