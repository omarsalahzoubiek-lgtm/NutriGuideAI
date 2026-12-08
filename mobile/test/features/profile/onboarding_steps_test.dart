import 'package:flutter_test/flutter_test.dart';
import 'package:nutriguide/features/profile/domain/onboarding_steps.dart';
import 'package:nutriguide/features/profile/domain/profile_draft.dart';

void main() {
  const base = <OnboardingStep>[
    OnboardingStep.about,
    OnboardingStep.measure,
    OnboardingStep.goal,
    OnboardingStep.activity,
    OnboardingStep.care,
    OnboardingStep.allergy,
    OnboardingStep.cuisine,
    OnboardingStep.rhythm,
  ];

  test('maintain, lose, and gain', () {
    expect(onboardingSteps(const ProfileDraft()), base);
    expect(onboardingSteps(const ProfileDraft(goal: 'MAINTAIN')), base);
    expect(
      onboardingSteps(const ProfileDraft(goal: 'LOSE')),
      _insert(base, OnboardingStep.goal, OnboardingStep.pace),
    );
    expect(
      onboardingSteps(const ProfileDraft(goal: 'GAIN')),
      _insert(base, OnboardingStep.goal, OnboardingStep.pace),
    );
  });

  test('diabetes adds safety and heart disease adds fluid', () {
    final diabetes = onboardingSteps(
      const ProfileDraft(conditionCodes: <String>['DIABETES_T2']),
    );
    expect(
      diabetes,
      _insert(base, OnboardingStep.allergy, OnboardingStep.safety),
    );

    final heart = onboardingSteps(
      const ProfileDraft(conditionCodes: <String>['HEART_DISEASE']),
    );
    expect(heart, <OnboardingStep>[...base, OnboardingStep.fluid]);

    final both = onboardingSteps(
      const ProfileDraft(
        conditionCodes: <String>['DIABETES_T2', 'HEART_DISEASE'],
      ),
    );
    expect(both.contains(OnboardingStep.safety), isTrue);
    expect(both.contains(OnboardingStep.fluid), isTrue);
    expect(
      both.indexOf(OnboardingStep.safety),
      lessThan(both.indexOf(OnboardingStep.rhythm)),
    );
    expect(both.indexOf(OnboardingStep.fluid), both.length - 1);
  });

  test('changing the goal removes pace and lands back on goal', () {
    const lose = ProfileDraft(goal: 'LOSE');
    final before = onboardingSteps(lose);
    final paceIndex = before.indexOf(OnboardingStep.pace);
    final after = onboardingSteps(const ProfileDraft(goal: 'MAINTAIN'));

    expect(before.contains(OnboardingStep.pace), isTrue);
    expect(after.contains(OnboardingStep.pace), isFalse);
    expect(
      resolveStepIndex(before, paceIndex, after),
      after.indexOf(OnboardingStep.goal),
    );
  });

  test('a clinician fluid flag on the selected code adds fluid', () {
    final steps = onboardingSteps(
      const ProfileDraft(conditionCodes: <String>['OTHER']),
      clinicianFluidCodes: const <String>{'OTHER'},
    );

    expect(steps.last, OnboardingStep.fluid);
  });

  test('two data pages keep conditional validation and optional fields', () {
    final draft = ProfileDraft(
      sex: 'MALE',
      birthDate: DateTime(1996, 1, 1),
      goal: 'MAINTAIN',
      activity: 'LIGHT',
      declinedConditions: true,
    );
    expect(onboardingDataPageCount, 2);
    expect(onboardingDataPageIsValid(0, draft), isTrue);
    expect(onboardingDataPageIsValid(1, draft), isTrue);
    final diabetes = draft.copyWith(
      conditionCodes: <String>['DIABETES_T2'],
      declinedConditions: false,
    );
    expect(onboardingDataPageIsValid(1, diabetes), isFalse);
    expect(
      onboardingDataPageIsValid(1, diabetes.copyWith(insulin: false)),
      isTrue,
    );
    final heart = draft.copyWith(
      conditionCodes: <String>['HEART_DISEASE'],
      declinedConditions: false,
    );
    expect(onboardingDataPageIsValid(1, heart), isFalse);
    expect(
      onboardingDataPageIsValid(1, heart.copyWith(doctorSetWater: false)),
      isTrue,
    );
    expect(
      onboardingDataPageIsValid(
        1,
        draft.copyWith(sleepMinutes: draft.wakeMinutes),
      ),
      isFalse,
    );
  });
}

List<OnboardingStep> _insert(
  List<OnboardingStep> steps,
  OnboardingStep after,
  OnboardingStep extra,
) {
  final copy = <OnboardingStep>[...steps];
  copy.insert(copy.indexOf(after) + 1, extra);
  return copy;
}
