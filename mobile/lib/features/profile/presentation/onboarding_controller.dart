import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/locale/locale_controller.dart';
import '../../../core/network/app_failure.dart';
import '../../auth/data/auth_repository_impl.dart';
import '../../auth/domain/session.dart';
import '../../auth/presentation/session_controller.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/data/user_context.dart';
import '../../plan/domain/cached_user.dart';
import '../../reference/data/reference_repository.dart';
import '../../reference/domain/reference_data.dart';
import '../../reminders/data/reminders_controller.dart';
import '../data/device_timezone.dart';
import '../data/profile_editor.dart';
import '../data/profile_repository.dart';
import '../domain/onboarding_steps.dart';
import '../domain/pace_rules.dart';
import '../domain/profile_draft.dart';
import '../domain/profile_error_step.dart';
import '../domain/profile_result.dart';

final onboardingNowProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

enum OnboardingPhase { checking, ready, saving, result }

class OnboardingState {
  const OnboardingState({
    this.phase = OnboardingPhase.checking,
    this.draft = const ProfileDraft(),
    this.stepIndex = 0,
    this.forward = true,
    this.reference,
    this.loadError,
    this.result,
    this.timezoneFellBack = false,
    this.fieldError,
    this.actionError,
    this.editing = false,
    this.edit,
  });

  final OnboardingPhase phase;
  final ProfileDraft draft;
  final int stepIndex;
  final bool forward;
  final ReferenceData? reference;
  final Object? loadError;
  final ProfileResult? result;
  final bool timezoneFellBack;
  final AppFailure? fieldError;
  final AppFailure? actionError;

  /// Editing an existing profile from «حسابي» (#309): the same steps, opened
  /// from a list, saved one at a time. stepIndex -1 is the list.
  final bool editing;
  final EditableProfile? edit;

  List<OnboardingStep> get steps => onboardingSteps(
    draft,
    clinicianFluidCodes: clinicianFluidCodes(reference),
  );

  OnboardingStep? get step {
    final list = steps;
    if (stepIndex < 0 || stepIndex >= list.length) {
      return null;
    }
    return list[stepIndex];
  }

  OnboardingState copyWith({
    OnboardingPhase? phase,
    ProfileDraft? draft,
    int? stepIndex,
    bool? forward,
    Object? reference = _keep,
    Object? loadError = _keep,
    Object? result = _keep,
    bool? timezoneFellBack,
    Object? fieldError = _keep,
    Object? actionError = _keep,
    bool? editing,
    Object? edit = _keep,
  }) {
    return OnboardingState(
      phase: phase ?? this.phase,
      draft: draft ?? this.draft,
      stepIndex: stepIndex ?? this.stepIndex,
      forward: forward ?? this.forward,
      reference: reference == _keep
          ? this.reference
          : reference as ReferenceData?,
      loadError: loadError == _keep ? this.loadError : loadError,
      result: result == _keep ? this.result : result as ProfileResult?,
      timezoneFellBack: timezoneFellBack ?? this.timezoneFellBack,
      fieldError: fieldError == _keep
          ? this.fieldError
          : fieldError as AppFailure?,
      actionError: actionError == _keep
          ? this.actionError
          : actionError as AppFailure?,
      editing: editing ?? this.editing,
      edit: edit == _keep ? this.edit : edit as EditableProfile?,
    );
  }
}

const _keep = Object();

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

class OnboardingController extends Notifier<OnboardingState> {
  var _started = false;

  @override
  OnboardingState build() {
    ref.listen(sessionControllerProvider, (previous, next) {
      if (next is! SignedIn) {
        _reset();
        return;
      }
      final previousId = previous is SignedIn ? previous.account?.userId : null;
      final nextId = next.account?.userId;
      if (previousId != null && nextId != null && previousId != nextId) {
        _reset();
      }
    });
    ref.listen(localeProvider, (previous, next) {
      if (previous == null || previous.languageCode == next.languageCode) {
        return;
      }
      if (_started && state.reference != null) {
        unawaited(reloadReference());
      }
    });
    return const OnboardingState();
  }

  Future<void> start() async {
    if (_started) {
      return;
    }
    _started = true;
    state = state.copyWith(phase: OnboardingPhase.checking, loadError: null);
    final redirected = await _redirectIfProfileExists();
    if (!ref.mounted || redirected) {
      return;
    }
    await reloadReference();
  }

  Future<void> reloadReference() async {
    try {
      final locale = ref.read(localeProvider).languageCode;
      final data = await ref
          .read(referenceRepositoryProvider)
          .load(locale: locale);
      if (!ref.mounted) {
        return;
      }
      final today = ref.read(onboardingNowProvider)();
      final birth = state.draft.birthDate ?? defaultBirthDate(today);
      final phase = state.phase == OnboardingPhase.checking
          ? OnboardingPhase.ready
          : state.phase;
      state = state.copyWith(
        phase: phase,
        reference: data,
        loadError: null,
        draft: state.draft.copyWith(birthDate: birth),
      );
    } on Object catch (error) {
      if (!ref.mounted || state.reference != null) {
        return;
      }
      state = state.copyWith(phase: OnboardingPhase.ready, loadError: error);
    }
  }

  void selectSex(String sex) {
    _edit(state.draft.copyWith(sex: sex));
  }

  void setBirthDate(DateTime date) {
    final today = ref.read(onboardingNowProvider)();
    final next = clampBirthDate(date, today);
    final current = state.draft.birthDate;
    if (current != null &&
        current.year == next.year &&
        current.month == next.month &&
        current.day == next.day) {
      return;
    }
    _edit(state.draft.copyWith(birthDate: next));
  }

  void setHeight(double heightCm) {
    if ((state.draft.heightCm - heightCm).abs() < 1e-9) {
      return;
    }
    _edit(_reconcileGoal(state.draft.copyWith(heightCm: heightCm)));
  }

  void setWeight(double weightKg) {
    if ((state.draft.weightKg - weightKg).abs() < 1e-9) {
      return;
    }
    _edit(_reconcileGoal(state.draft.copyWith(weightKg: weightKg)));
  }

  void setGoal(String goal) {
    final draft = state.draft;
    if (goal == 'LOSE' &&
        !loseIsOffered(heightCm: draft.heightCm, weightKg: draft.weightKg)) {
      return;
    }
    if (goal == 'GAIN' && !gainIsOffered(weightKg: draft.weightKg)) {
      return;
    }
    if (goal == 'MAINTAIN') {
      _edit(
        draft.copyWith(goal: goal, targetWeightKg: null, weeklyRateKg: null),
      );
      return;
    }
    _edit(
      draft.copyWith(
        goal: goal,
        targetWeightKg: defaultTargetKg(
          goal: goal,
          heightCm: draft.heightCm,
          weightKg: draft.weightKg,
        ),
        weeklyRateKg: defaultRateKg(goal: goal, weightKg: draft.weightKg),
      ),
    );
  }

  void setTargetWeight(double kg) {
    final current = state.draft.targetWeightKg;
    if (current != null && (current - kg).abs() < 1e-9) {
      return;
    }
    _edit(state.draft.copyWith(targetWeightKg: kg));
  }

  void setRate(double rateKg) {
    if (!rateIsAllowed(
      goal: state.draft.goal,
      weightKg: state.draft.weightKg,
      rateKg: rateKg,
    )) {
      return;
    }
    _edit(state.draft.copyWith(weeklyRateKg: rateKg));
  }

  void setActivity(String activity) {
    _edit(state.draft.copyWith(activity: activity));
  }

  void toggleCondition(String code) {
    final next = <String>[...state.draft.conditionCodes];
    if (next.contains(code)) {
      next.remove(code);
    } else {
      next.add(code);
    }
    _edit(_clearHiddenAnswers(state.draft, next, declined: false));
  }

  void declineConditions() {
    _edit(_clearHiddenAnswers(state.draft, const <String>[], declined: true));
  }

  void cycleAllergen(String code) {
    final next = Map<String, String>.of(state.draft.allergens);
    final current = next[code];
    if (current == null) {
      next[code] = 'AVOID';
    } else if (current == 'AVOID') {
      next[code] = 'SEVERE';
    } else {
      next.remove(code);
    }
    _edit(state.draft.copyWith(allergens: next));
  }

  /// Adds or removes a preferred cuisine; the server takes at most ten.
  void toggleCuisine(String code) {
    final next = <String>[...state.draft.cuisines];
    if (!next.remove(code)) {
      if (next.length >= 10) {
        return;
      }
      next.add(code);
    }
    _edit(state.draft.copyWith(cuisines: next));
  }

  void setInsulin(bool usesInsulin) {
    _edit(state.draft.copyWith(insulin: usesInsulin));
  }

  void shiftWake(int minutes) {
    _edit(
      state.draft.copyWith(
        wakeMinutes: _shift(state.draft.wakeMinutes, minutes),
      ),
    );
  }

  void setWakeTime(int minutes) {
    if (minutes >= 0 && minutes < 1440) {
      _edit(state.draft.copyWith(wakeMinutes: minutes));
    }
  }

  void setSleepTime(int minutes) {
    if (minutes >= 0 && minutes < 1440) {
      _edit(state.draft.copyWith(sleepMinutes: minutes));
    }
  }

  void shiftSleep(int minutes) {
    _edit(
      state.draft.copyWith(
        sleepMinutes: _shift(state.draft.sleepMinutes, minutes),
      ),
    );
  }

  void setDoctorWater(bool doctorSet) {
    _edit(
      state.draft.copyWith(
        doctorSetWater: doctorSet,
        waterGoalMl: doctorSet ? state.draft.waterGoalMl : null,
      ),
    );
  }

  void setWaterGoal(int? ml) {
    _edit(state.draft.copyWith(doctorSetWater: true, waterGoalMl: ml));
  }

  void next({required bool reduceMotion}) {
    if (state.phase != OnboardingPhase.ready) {
      return;
    }
    final page = onboardingDataPage(state.step);
    if (!onboardingDataPageIsValid(
      page,
      state.draft,
      clinicianFluidCodes: clinicianFluidCodes(state.reference),
    )) {
      return;
    }
    if (page == onboardingDataPageCount - 1) {
      unawaited(submit(reduceMotion: reduceMotion));
      return;
    }
    state = state.copyWith(
      stepIndex: state.steps.indexOf(OnboardingStep.activity),
      forward: true,
      fieldError: null,
      actionError: null,
    );
  }

  void back() {
    if (state.phase == OnboardingPhase.result) {
      state = state.copyWith(phase: OnboardingPhase.ready, forward: false);
      return;
    }
    if (onboardingDataPage(state.step) == 0) {
      return;
    }
    state = state.copyWith(
      stepIndex: 0,
      forward: false,
      fieldError: null,
      actionError: null,
    );
  }

  Future<void> submit({required bool reduceMotion}) async {
    if (state.phase == OnboardingPhase.saving) {
      return;
    }
    for (final step in state.steps) {
      if (!stepIsValid(step, state.draft)) {
        state = state.copyWith(
          phase: OnboardingPhase.ready,
          stepIndex: state.steps.indexOf(step),
          forward: false,
        );
        return;
      }
    }
    state = state.copyWith(
      phase: OnboardingPhase.saving,
      fieldError: null,
      actionError: null,
      timezoneFellBack: false,
    );
    final started = DateTime.now();
    try {
      final timezone = await ref.read(timezoneSourceProvider).ianaName();
      if (!ref.mounted) {
        return;
      }
      final outcome = await ref
          .read(profileRepositoryProvider)
          .save(state.draft, timezone: timezone);
      if (!reduceMotion) {
        final remaining =
            const Duration(milliseconds: 1200) -
            DateTime.now().difference(started);
        if (remaining > Duration.zero) {
          await Future<void>.delayed(remaining);
        }
      }
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        phase: OnboardingPhase.result,
        result: outcome.result,
        timezoneFellBack: outcome.usedUtcFallback,
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted) {
        return;
      }
      _showFailure(failure);
    } on Object {
      if (!ref.mounted) {
        return;
      }
      _showFailure(const UnexpectedResponse(null));
    }
  }

  Future<void> finish() async {
    final result = state.result;
    final target = result?.target;
    if (result != null && result.showPersonalPlan && target != null) {
      ref
          .read(userContextProvider.notifier)
          .replace(
            CachedUser(
              eligible: true,
              goalType: result.goalType,
              conditions: List<String>.of(state.draft.conditionCodes),
              allergenCodes: state.draft.allergens.keys.toList(),
              hasDislike: false,
              target: EnergyTarget(
                kcal: target.kcal,
                bmrKcal: target.bmrKcal.toDouble(),
                tdeeKcal: target.tdeeKcal.toDouble(),
              ),
            ),
          );
      ref.read(launchShowcaseProvider.notifier).open();
    } else {
      ref.read(launchShowcaseProvider.notifier).close();
    }
    ref.read(recheckOnboardingProvider.notifier).close();
    await ref.read(sessionControllerProvider.notifier).completeOnboarding();
  }

  /// Opens the edit list with the saved profile (#309). A failure to read it
  /// (offline) leaves nothing to save.
  Future<void> startEdit() async {
    _started = false;
    state = const OnboardingState(editing: true);
    try {
      final edit = await ref.read(profileEditorProvider).load();
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(draft: edit.draft, edit: edit, stepIndex: -1);
    } on Object catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(phase: OnboardingPhase.ready, loadError: error);
      return;
    }
    await reloadReference();
  }

  void openStep(OnboardingStep step) {
    final index = state.steps.indexOf(step);
    if (index < 0) {
      return;
    }
    state = state.copyWith(
      stepIndex: index,
      forward: true,
      fieldError: null,
      actionError: null,
    );
  }

  void closeStep() {
    state = state.copyWith(
      stepIndex: -1,
      forward: false,
      fieldError: null,
      actionError: null,
      phase: OnboardingPhase.ready,
    );
  }

  /// True when every step of the edited draft is complete.
  bool get editIsValid {
    final draft = state.draft;
    return state.steps.every((OnboardingStep step) => stepIsValid(step, draft));
  }

  Future<void> saveEdit() async {
    final edit = state.edit;
    if (edit == null || state.phase == OnboardingPhase.saving || !editIsValid) {
      return;
    }
    state = state.copyWith(
      phase: OnboardingPhase.saving,
      fieldError: null,
      actionError: null,
    );
    try {
      final result = await ref
          .read(profileEditorProvider)
          .save(state.draft, edit);
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(phase: OnboardingPhase.result, result: result);
    } on AppFailure catch (failure) {
      if (!ref.mounted) {
        return;
      }
      _showFailure(failure);
    } on Object {
      if (!ref.mounted) {
        return;
      }
      _showFailure(const UnexpectedResponse(null));
    }
  }

  /// Leaves the edit flow: targets and today are read again; plans already
  /// built keep their target (#309).
  Future<void> finishEdit() async {
    _reset();
    try {
      await ref.read(userContextRefreshProvider)();
      await ref
          .read(todayRepositoryProvider)
          .refreshDay(ref.read(planClockProvider)());
    } on Object {
      // The next refresh reads them.
    }
    // New wake and sleep times move the meal windows (#313).
    try {
      await ref.read(remindersProvider.notifier).reschedule();
    } on Object {
      // Scheduled again on the next start.
    }
  }

  Future<bool> _redirectIfProfileExists() async {
    try {
      final account = await ref.read(authRepositoryProvider).currentAccount();
      if (!ref.mounted) {
        return true;
      }
      if (account.hasProfile) {
        ref.read(sessionControllerProvider.notifier).adopt(account);
        return true;
      }
    } on Object {
      return false;
    }
    return false;
  }

  void _showFailure(AppFailure failure) {
    final fields = failure is ApiProblem
        ? fieldsFromLocs(failure.errors.map((issue) => issue.loc))
        : const <String>[];
    final step = failure is ApiProblem
        ? stepForProfileError(code: failure.code, fields: fields)
        : null;
    if (step != null) {
      final index = state.steps.indexOf(step);
      state = state.copyWith(
        phase: OnboardingPhase.ready,
        stepIndex: index < 0 ? state.stepIndex : index,
        forward: false,
        fieldError: failure,
        actionError: null,
      );
      return;
    }
    state = state.copyWith(
      phase: OnboardingPhase.ready,
      actionError: failure,
      fieldError: null,
    );
  }

  void _edit(ProfileDraft draft) {
    final previous = state.steps;
    final next = onboardingSteps(
      draft,
      clinicianFluidCodes: clinicianFluidCodes(state.reference),
    );
    final index = resolveStepIndex(previous, state.stepIndex, next);
    state = state.copyWith(draft: draft, stepIndex: index, fieldError: null);
  }

  ProfileDraft _reconcileGoal(ProfileDraft draft) {
    final goal = draft.goal;
    if (goal == 'LOSE' &&
        !loseIsOffered(heightCm: draft.heightCm, weightKg: draft.weightKg)) {
      return draft.copyWith(
        goal: null,
        targetWeightKg: null,
        weeklyRateKg: null,
      );
    }
    if (goal == 'GAIN' && !gainIsOffered(weightKg: draft.weightKg)) {
      return draft.copyWith(
        goal: null,
        targetWeightKg: null,
        weeklyRateKg: null,
      );
    }
    if (!paceApplies(goal)) {
      return draft;
    }
    final bounds = targetWeightBounds(
      goal: goal,
      heightCm: draft.heightCm,
      weightKg: draft.weightKg,
    );
    if (bounds == null) {
      return draft.copyWith(
        goal: null,
        targetWeightKg: null,
        weeklyRateKg: null,
      );
    }
    final currentTarget = draft.targetWeightKg;
    final target = currentTarget != null && bounds.contains(currentTarget)
        ? currentTarget
        : defaultTargetKg(
            goal: goal,
            heightCm: draft.heightCm,
            weightKg: draft.weightKg,
          );
    final currentRate = draft.weeklyRateKg;
    final rate =
        currentRate != null &&
            rateIsAllowed(
              goal: goal,
              weightKg: draft.weightKg,
              rateKg: currentRate,
            )
        ? currentRate
        : defaultRateKg(goal: goal, weightKg: draft.weightKg);
    return draft.copyWith(targetWeightKg: target, weeklyRateKg: rate);
  }

  ProfileDraft _clearHiddenAnswers(
    ProfileDraft draft,
    List<String> codes, {
    required bool declined,
  }) {
    final diabetes = codes.contains('DIABETES_T2');
    final fluid = codes.any(clinicianFluidCodes(state.reference).contains);
    return draft.copyWith(
      conditionCodes: codes,
      declinedConditions: declined,
      insulin: diabetes ? draft.insulin : null,
      doctorSetWater: fluid ? draft.doctorSetWater : null,
      waterGoalMl: fluid ? draft.waterGoalMl : null,
    );
  }

  int _shift(int minutes, int delta) {
    final next = (minutes + delta) % 1440;
    return next < 0 ? next + 1440 : next;
  }

  void _reset() {
    _started = false;
    state = const OnboardingState();
  }
}
