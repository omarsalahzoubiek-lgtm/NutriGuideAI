import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nutriguide/core/l10n/app_localizations.dart';
import 'package:nutriguide/core/network/app_failure.dart';
import 'package:nutriguide/core/theme/app_theme.dart';
import 'package:nutriguide/features/auth/domain/account_info.dart';
import 'package:nutriguide/features/auth/domain/session.dart';
import 'package:nutriguide/features/profile/domain/profile_repository.dart';
import 'package:nutriguide/features/profile/domain/profile_result.dart';
import 'package:nutriguide/features/profile/presentation/how_calculated_sheet.dart';
import 'package:nutriguide/features/profile/presentation/onboarding_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/onboarding_fakes.dart';
import '../../support/pump_app.dart';

void main() {
  testNutriguide(
    'happy path reaches the result and keeps answers out of preferences',
    (tester) async {
      final profile = FakeProfileRepository(
        outcome: ProfileSaveOutcome(
          result: sampleResult(floorApplied: true),
          usedUtcFallback: false,
        ),
      );
      final auth = FakeAuthRepository(
        restored: const SignedIn(account: AccountInfo(hasProfile: false)),
      );
      await pumpNutriguide(tester, auth: auth, profile: profile);

      expect(find.text('عرّفنا بنفسك'), findsOneWidget);
      expect(find.byKey(const Key('onb-data-page-1')), findsOneWidget);
      // Years read «1996», never «1,996» (P2z).
      expect(find.textContaining(RegExp(r'1[,٬]996')), findsNothing);
      expect(find.textContaining('1996'), findsOneWidget);
      await _tap(tester, 'onb-sex-FEMALE');

      expect(find.text('ما هدفكِ؟'), findsOneWidget);
      await _tap(tester, 'onb-goal-LOSE');
      await _tap(tester, 'onb-open-pace');
      expect(find.byKey(const Key('onb-details-pace')), findsOneWidget);
      await _tap(tester, 'onb-details-done');
      await _next(tester);
      expect(find.byKey(const Key('onb-data-page-2')), findsOneWidget);
      await _tap(tester, 'onb-activity-LIGHT');
      await _tap(tester, 'onb-open-health');
      await _tap(tester, 'onb-care-NONE');
      await _tap(tester, 'onb-details-done');
      await _tap(tester, 'onb-open-allergy');

      expect(
        find.byKey(const Key('allergen-icon-ZZZ-fork-and-knife')),
        findsOneWidget,
      );
      await _tap(tester, 'onb-details-done');

      // Cuisine: a preference, optional.
      await _tap(tester, 'onb-open-cuisine');
      expect(find.text('أي المطابخ تحب؟'), findsOneWidget);
      await _tap(tester, 'onb-cuisine-LIBYAN');
      await _tap(tester, 'onb-details-done');
      await _next(tester);

      expect(find.byKey(const Key('onb-kcal')), findsOneWidget);
      expect(find.byKey(const Key('onb-data-page-1')), findsNothing);
      expect(find.byKey(const Key('onb-data-page-2')), findsNothing);
      expect(profile.lastDraft?.cuisines, <String>['LIBYAN']);
      await tester.ensureVisible(find.byKey(const Key('onb-how')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onb-how')));
      await tester.pumpAndSettle();

      final factor = NumberFormat.decimalPatternDigits(
        locale: 'ar',
        decimalDigits: 3,
      ).format(2325 / 1500);
      expect(find.textContaining(factor), findsWidgets);
      expect(find.byKey(const Key('calc-resting')), findsOneWidget);
      expect(find.byKey(const Key('calc-activity')), findsOneWidget);
      expect(find.byKey(const Key('calc-adjustment')), findsOneWidget);
      expect(find.byKey(const Key('calc-floor')), findsOneWidget);
      expect(find.byKey(const Key('calc-daily')), findsOneWidget);

      Navigator.of(tester.element(find.byKey(const Key('calc-floor')))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onb-finish')));
      await tester.pumpAndSettle();

      expect(find.text('نبني خطتك الآن'), findsOneWidget);
      expect(profile.calls, 1);
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    },
  );

  testNutriguide('the floor line is hidden when the server did not apply it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: HowCalculatedSheet(
            goalType: 'LOSE',
            lines: calculationLines(target: sampleTarget(), goalType: 'LOSE'),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('calc-floor')), findsNothing);
    expect(find.byKey(const Key('calc-activity')), findsOneWidget);
    expect(find.byKey(const Key('calc-adjustment')), findsOneWidget);
  });

  testNutriguide('insulin answers open the general mode', (tester) async {
    final profile = FakeProfileRepository(
      outcome: ProfileSaveOutcome(
        result: sampleResult(
          eligible: false,
          reasons: const <String>['UNSUPPORTED_CONDITION:DIABETES_INSULIN'],
          waterMl: null,
        ),
        usedUtcFallback: false,
      ),
    );
    await pumpNutriguide(
      tester,
      auth: FakeAuthRepository(
        restored: const SignedIn(account: AccountInfo(hasProfile: false)),
      ),
      profile: profile,
    );

    await _completeBasics(tester);
    await _tap(tester, 'onb-activity-SEDENTARY');
    await _tap(tester, 'onb-open-health');
    await _tap(tester, 'onb-care-DIABETES_T2');
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('onb-details-done')))
          .onPressed,
      isNull,
    );
    await _tap(tester, 'onb-insulin-yes');
    await _tap(tester, 'onb-details-done');
    await _next(tester);

    expect(find.byKey(const Key('onb-general')), findsOneWidget);
    expect(
      find.text('استخدام الإنسولين يحتاج تخطيطًا مع طبيبك لا يغطيه التطبيق'),
      findsOneWidget,
    );
    expect(profile.lastDraft?.insulin, isTrue);
  });

  testNutriguide('an under-18 reason shows the adults message', (tester) async {
    await pumpNutriguide(
      tester,
      auth: FakeAuthRepository(
        restored: const SignedIn(account: AccountInfo(hasProfile: false)),
      ),
      profile: FakeProfileRepository(
        outcome: ProfileSaveOutcome(
          result: sampleResult(
            eligible: false,
            reasons: const <String>['UNDER_18'],
            waterMl: null,
          ),
          usedUtcFallback: false,
        ),
      ),
    );

    await _completeBasics(tester);
    await _tap(tester, 'onb-activity-SEDENTARY');
    await _tap(tester, 'onb-open-health');
    await _tap(tester, 'onb-care-NONE');
    await _tap(tester, 'onb-details-done');
    await _next(tester);

    expect(find.text('الخطة الشخصية مخصصة للبالغين'), findsOneWidget);
    expect(find.text('ادخل التطبيق'), findsOneWidget);
  });

  testNutriguide('back returns to the previous step and keeps the answer', (
    tester,
  ) async {
    await pumpNutriguide(
      tester,
      auth: FakeAuthRepository(
        restored: const SignedIn(account: AccountInfo(hasProfile: false)),
      ),
    );

    await _tap(tester, 'onb-sex-FEMALE');
    await _tap(tester, 'onb-goal-MAINTAIN');
    await _next(tester);
    expect(find.byKey(const Key('onb-data-page-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('onb-back')));
    await tester.pumpAndSettle();

    expect(find.text('عرّفنا بنفسك'), findsOneWidget);
    final semantics = tester.getSemantics(
      find.byKey(const Key('onb-sex-FEMALE')),
    );
    expect(semantics.label, contains('أنثى'));
    expect(semantics.flagsCollection.isSelected.name, 'isTrue');
    expect(semantics.flagsCollection.isButton, isTrue);
    await _next(tester);
    await _tap(tester, 'onb-activity-LIGHT');
    await _tap(tester, 'onb-open-health');
    await _tap(tester, 'onb-care-NONE');
    await _tap(tester, 'onb-details-done');
    await _next(tester);
    expect(find.byKey(const Key('onb-kcal')), findsOneWidget);
    await _tap(tester, 'onb-back');
    expect(find.byKey(const Key('onb-data-page-2')), findsOneWidget);
    final activity = tester.widget<ChoiceChip>(
      find.byKey(const Key('onb-activity-LIGHT')),
    );
    expect(activity.selected, isTrue);
  });

  testNutriguide('english at text scale 1.3 lays out without overflow', (
    tester,
  ) async {
    await pumpNutriguide(
      tester,
      auth: FakeAuthRepository(
        restored: const SignedIn(account: AccountInfo(hasProfile: false)),
      ),
      logicalSize: const Size(320, 640),
      textScale: 1.3,
      storedLocale: 'en',
    );

    expect(find.text('Tell us about you'), findsOneWidget);
    await _completeBasics(tester, goal: 'LOSE');
    await _tap(tester, 'onb-activity-LIGHT');
    await _tap(tester, 'onb-open-health');
    await _tap(tester, 'onb-care-NONE');
    await _tap(tester, 'onb-details-done');
    await _next(tester);
    expect(find.text('How did we calculate this?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testNutriguide(
    'clinical water details stay required inside the health sheet',
    (tester) async {
      final profile = FakeProfileRepository();
      await pumpNutriguide(
        tester,
        auth: FakeAuthRepository(
          restored: const SignedIn(account: AccountInfo(hasProfile: false)),
        ),
        profile: profile,
        logicalSize: const Size(320, 640),
      );
      await _completeBasics(tester);
      await _tap(tester, 'onb-activity-LIGHT');
      await _tap(tester, 'onb-open-health');
      await _tap(tester, 'onb-care-HEART_DISEASE');
      await _tap(tester, 'onb-required-detail');
      expect(find.byKey(const Key('onb-fluid-none')), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('onb-details-done')))
            .onPressed,
        isNull,
      );
      await _tap(tester, 'onb-fluid-doctor');
      final amount = find.byKey(const Key('onb-fluid-ml'));
      await tester.ensureVisible(amount);
      await tester.pumpAndSettle();
      await tester.enterText(amount, '499');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('onb-details-done')))
            .onPressed,
        isNull,
      );
      await tester.enterText(amount, '1500');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await _tap(tester, 'onb-details-done');
      await _next(tester);
      expect(profile.calls, 1);
      expect(profile.lastDraft?.conditionCodes, contains('HEART_DISEASE'));
      expect(profile.lastDraft?.doctorSetWater, isTrue);
      expect(profile.lastDraft?.waterGoalMl, 1500);
    },
  );

  testNutriguide(
    'dismissing health details cannot skip required insulin answers',
    (tester) async {
      await pumpNutriguide(
        tester,
        auth: FakeAuthRepository(
          restored: const SignedIn(account: AccountInfo(hasProfile: false)),
        ),
      );
      await _completeBasics(tester);
      await _tap(tester, 'onb-activity-LIGHT');
      await _tap(tester, 'onb-open-health');
      await _tap(tester, 'onb-care-DIABETES_T2');
      await _tap(tester, 'onb-details-close');
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('onb-continue')))
            .onPressed,
        isNull,
      );
      await _tap(tester, 'onb-open-health');
      await _tap(tester, 'onb-insulin-no');
      await _tap(tester, 'onb-care-NONE');
      await _tap(tester, 'onb-details-done');
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const Key('onb-data-page-2'))),
      );
      expect(
        container.read(onboardingControllerProvider).draft.insulin,
        isNull,
      );
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('onb-continue')))
            .onPressed,
        isNotNull,
      );
    },
  );

  for (final locale in <String>['ar', 'en']) {
    for (final brightness in <Brightness>[Brightness.light, Brightness.dark]) {
      testNutriguide('two data pages at 320x640 $locale ${brightness.name}', (
        tester,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        await pumpNutriguide(
          tester,
          auth: FakeAuthRepository(
            restored: const SignedIn(account: AccountInfo(hasProfile: false)),
          ),
          askName: true,
          logicalSize: const Size(320, 640),
          storedLocale: locale,
        );
        expect(find.byKey(const Key('onb-name-page')), findsOneWidget);
        expect(find.byKey(const Key('onb-step-progress')), findsNothing);
        await _tap(tester, 'onb-name-skip');
        final l10n = AppLocalizations.of(
          tester.element(find.byKey(const Key('onb-data-page-1'))),
        );
        expect(find.text(l10n.onbStepProgress(1, 2)), findsOneWidget);
        await _completeBasics(tester);
        expect(find.text(l10n.onbStepProgress(2, 2)), findsOneWidget);
        await _tap(tester, 'onb-wake-time');
        expect(find.byType(TimePickerDialog), findsOneWidget);
        Navigator.pop(tester.element(find.byType(TimePickerDialog)));
        await tester.pumpAndSettle();
        await _tap(tester, 'onb-activity-LIGHT');
        await _tap(tester, 'onb-open-health');
        await _tap(tester, 'onb-care-NONE');
        await _tap(tester, 'onb-details-done');
        await _next(tester);
        expect(find.byKey(const Key('onb-kcal')), findsOneWidget);
        expect(find.text(l10n.onbStepProgress(2, 2)), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testNutriguide('a profile that already exists opens home', (tester) async {
    final auth = FakeAuthRepository(
      restored: const SignedIn(account: AccountInfo(hasProfile: false)),
    );
    var calls = 0;
    auth.onAccount = () async {
      calls += 1;
      if (calls == 1) {
        throw const NetworkUnavailable();
      }
      return const AccountInfo(hasProfile: true, email: 'a@b.co');
    };
    await pumpNutriguide(tester, auth: auth);

    expect(find.byKey(const Key('today-screen')), findsOneWidget);
    expect(find.text('عرّفنا بنفسك'), findsNothing);
  });
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('onb-continue')));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _completeBasics(
  WidgetTester tester, {
  String goal = 'MAINTAIN',
}) async {
  await _tap(tester, 'onb-sex-MALE');
  await _tap(tester, 'onb-goal-$goal');
  await _next(tester);
}
