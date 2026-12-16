import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/core/l10n/app_localizations.dart';
import 'package:nutriguide/core/sync/sync_engine.dart';
import 'package:nutriguide/core/theme/app_theme.dart';
import 'package:nutriguide/features/custom_nutrition/data/custom_nutrition_api.dart';
import 'package:nutriguide/features/custom_nutrition/domain/plan_draft.dart';
import 'package:nutriguide/features/custom_nutrition/presentation/custom_nutrition_sheet.dart';
import 'package:nutriguide/features/logging/data/logging_providers.dart';
import 'package:nutriguide/features/plan/data/plan_providers.dart';
import 'package:nutriguide/features/plan/data/plan_sync.dart';

class _Sync extends Fake implements SyncTrigger {
  @override
  Future<SyncOutcome> now() async => SyncOutcome.done;
}

class _Api extends CustomNutritionApi {
  _Api() : super(Dio());
  Json? saved;
  int? id;
  final activations = <Json>[];
  bool warn = false;
  final sentPages = <int>[];

  @override
  Future<String> imageDraft(Uint8List bytes, String mime) async {
    expect(mime, 'image/jpeg');
    sentPages.add(bytes.first);
    return bytes.first == 1 ? '08:00 فطور: بيض' : '13:00 غداء: أرز';
  }

  @override
  Future<Json> savePlan(Json plan, {int? id}) async {
    saved = plan;
    this.id = id;
    return {...plan, 'id': id ?? 55};
  }

  @override
  Future<void> activate(int id, Json payload) async {
    activations.add({...payload});
    if (warn && payload['acknowledge_warnings'] == false) {
      final options = RequestOptions(path: '/custom-plans/$id/activate');
      throw DioException(
        requestOptions: options,
        response: Response<Json>(
          requestOptions: options,
          statusCode: 409,
          data: {
            'code': 'CUSTOM_PLAN_WARNINGS',
            'reasons': [
              'INGREDIENT_SAFETY_UNVERIFIED:بيض',
              'HEALTH_NUTRIENT_UNKNOWN:sodium',
            ],
          },
        ),
      );
    }
  }

  @override
  Future<List<Json>> plans() async => [
    {
      'id': 8,
      'name': 'جدول خاص',
      'target_kcal': null,
      'source': 'NUTRITIONIST',
      'days': [
        {
          'items': [
            {
              'slot': 'LUNCH',
              'clock_time': '13:30',
              'servings': 1.5,
              'meal': {
                'mode': 'MANUAL',
                'name': 'شوربة',
                'nutrients': {'fat_g': 0, 'kcal': 155},
              },
            },
            {
              'slot': 'DINNER',
              'clock_time': null,
              'servings': 2,
              'meal': {
                'mode': 'INGREDIENTS',
                'name': 'طبق',
                'items': [
                  {'label': 'أرز', 'grams': 50, 'ingredient_id': 12},
                ],
              },
            },
          ],
        },
      ],
    },
  ];
}

Finder key(String k) => find.byKey(Key(k));
Future<void> tap(WidgetTester t, String k) async {
  await t.ensureVisible(key(k));
  await t.pumpAndSettle();
  await t.tap(key(k));
  await t.pumpAndSettle();
}

Future<_Api> _open(
  WidgetTester t, {
  String lang = 'ar',
  bool dark = false,
  double scale = 1,
}) async {
  final api = _Api();
  t.view.physicalSize = const Size(320, 640);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        customNutritionApiProvider.overrideWithValue(api),
        planSyncProvider.overrideWithValue(const NoopPlanSync()),
        syncTriggerProvider.overrideWithValue(_Sync()),
        planClockProvider.overrideWithValue(() => DateTime(2026, 12, 16)),
      ],
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        locale: Locale(lang),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const Key('open'),
              onPressed: () =>
                  openCustomNutrition(context, date: '2026-12-16', plan: true),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tap(t, 'open');
  return api;
}

void main() {
  test(
    'Arabic dates, labels and fractions are parsed without inferring a slot',
    () {
      final days = parsePlanDraft(
        'اليوم الأول\n٨:٠٠ فطور: بيض\nغداء: ١٣:٣٠ أرز\nاليوم الثاني\nتفاحة',
      );
      expect(days, hasLength(2));
      final items = (days.first['items'] as List).map(jsonObject);
      expect(items.first['clock_time'], '08:00');
      expect(items.first['slot'], 'BREAKFAST');
      expect(items.last['clock_time'], '13:30');
      expect(items.last['slot'], 'LUNCH');
      expect(jsonObject((days.last['items'] as List).first)['slot'], isNull);
      expect(planNumber('١٫٥'), 1.5);
      expect(planNumber('۵,۲۵'), 5.25);
      expect(planNumber('1.0001'), isNull);
      expect(() => parsePlanDraft('٢٥:٠٠ عشاء: بيض'), throwsFormatException);
      expect(
        () => parsePlanDraft(List.filled(21, 'meal').join('\n')),
        throwsFormatException,
      );
      expect(
        () => parsePlanDraft(List.filled(32, 'meal').join('\n\n')),
        throwsFormatException,
      );
    },
  );

  for (final locale in ['ar', 'en']) {
    for (final dark in [false, true]) {
      testWidgets(
        '320x640 $locale dark=$dark adds a meal and copies a day without logging',
        (t) async {
          final api = await _open(t, lang: locale, dark: dark);
          await t.enterText(key('plan-name'), 'Plan');
          await tap(t, 'add-plan-meal');
          await t.enterText(key('meal-name'), 'Eggs');
          await tap(t, 'slot-BREAKFAST');
          await t.enterText(key('servings'), '١٫٥');
          await tap(t, 'meal-done');
          await tap(t, 'copy-day');
          await tap(t, 'edit-meal-0');
          await t.enterText(key('meal-name'), 'Fruit');
          await tap(t, 'meal-done');
          await tap(t, 'review-plan');
          await tap(t, 'save-plan');
          expect(api.saved?['days'], [
            for (final name in ['Eggs', 'Fruit'])
              {
                'items': [
                  {
                    'meal': {'name': name, 'mode': 'NAME_ONLY'},
                    'slot': 'BREAKFAST',
                    'servings': 1.5,
                    'clock_time': null,
                  },
                ],
              },
          ]);
          expect(api.activations, isEmpty);
          expect(t.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'PDF requires confirmation and returns ordered pages for review only',
    (t) async {
      const channel = MethodChannel('nutriguide/plan_pdf');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      var opened = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'pickPages');
        opened++;
        return [
          Uint8List.fromList([1]),
          Uint8List.fromList([2]),
        ];
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final api = await _open(t);
      for (final confirm in [false, true]) {
        await tap(t, 'import-plan');
        await t.tap(find.text('استيراد PDF'));
        await t.pumpAndSettle();
        expect(opened, 0);
        expect(api.sentPages, isEmpty);
        await t.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: confirm
                ? find.byType(FilledButton)
                : find.byType(TextButton),
          ),
        );
        await t.pumpAndSettle();
      }
      expect(opened, 1);
      expect(api.sentPages, [1, 2]);
      expect(
        t.widget<TextField>(key('plan-import-text')).controller!.text,
        '08:00 فطور: بيض\n\n13:00 غداء: أرز',
      );
      expect(api.saved, isNull);
      expect(api.activations, isEmpty);
      await tap(t, 'parse-plan');
      expect(api.saved, isNull);
      expect(api.activations, isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('saved manual nutrients and ingredients survive editing', (
    t,
  ) async {
    final api = await _open(t);
    await tap(t, 'saved-plans');
    await t.tap(find.text('جدول خاص'));
    await t.pumpAndSettle();
    await tap(t, 'edit-meal-0');
    expect(find.text('13:30'), findsOneWidget);
    await tap(t, 'meal-done');
    await tap(t, 'review-plan');
    await tap(t, 'save-plan');
    expect(api.id, 8);
    expect(api.saved?['source'], 'NUTRITIONIST');
    expect(api.saved?['days'], (await api.plans()).first['days']);
  });

  testWidgets(
    'unlabelled imports require a decision and warning cancellation never acknowledges',
    (t) async {
      final api = await _open(t)
        ..warn = true;
      await t.enterText(key('plan-name'), 'جدول');
      await tap(t, 'import-plan');
      await tap(t, 'paste-plan');
      await t.enterText(key('plan-import-text'), 'بيض\n\nغداء: أرز');
      await tap(t, 'parse-plan');
      await tap(t, 'review-plan');
      expect(key('activate-plan'), findsNothing);
      await tap(t, 'edit-meal-0');
      await tap(t, 'slot-BREAKFAST');
      await tap(t, 'meal-done');
      await tap(t, 'review-plan');
      await tap(t, 'activate-plan');
      expect(api.activations.single['duration_days'], 2);
      expect(api.activations.single['start_date'], '2026-12-16');
      expect(find.textContaining('INGREDIENT_SAFETY'), findsNothing);
      expect(find.textContaining('الصوديوم'), findsOneWidget);
      await t.tap(find.text('إلغاء'));
      await t.pumpAndSettle();
      expect(api.activations, hasLength(1));
      expect(api.activations.single['acknowledge_warnings'], false);
      expect(find.textContaining('لم تُفعّل'), findsOneWidget);
    },
  );

  testWidgets(
    'repeat range, Arabic input and explicit activation at larger text size',
    (t) async {
      final api = await _open(t, scale: 1.3);
      await tap(t, 'saved-plans');
      await t.tap(find.text('جدول خاص'));
      await t.pumpAndSettle();
      await tap(t, 'review-plan');
      await tap(t, 'repeat-plan');
      await t.enterText(key('duration'), '٩٣');
      await t.pumpAndSettle();
      expect(t.widget<FilledButton>(key('activate-plan')).onPressed, isNull);
      expect(api.activations, isEmpty);
      await t.enterText(key('duration'), '١٤');
      await t.pumpAndSettle();
      await tap(t, 'activate-plan');
      expect(api.activations.single, {
        'start_date': '2026-12-16',
        'duration_days': 14,
        'repeat': true,
        'acknowledge_warnings': false,
      });
      expect(key('open'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
