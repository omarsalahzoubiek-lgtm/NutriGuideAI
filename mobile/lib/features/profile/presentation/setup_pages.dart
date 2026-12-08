import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/motion.dart';
import '../../../core/ui/kit.dart';
import '../../../core/ui/motion.dart';
import '../../reference/domain/reference_data.dart';
import '../domain/bmi.dart';
import '../domain/onboarding_steps.dart';
import '../domain/pace_rules.dart';
import '../domain/profile_draft.dart';
import 'format_number.dart';
import 'onboarding_controller.dart';
import 'steps/about_step.dart';
import 'steps/activity_step.dart';
import 'steps/allergy_step.dart';
import 'steps/care_step.dart';
import 'steps/cuisine_step.dart';
import 'steps/fluid_step.dart';
import 'steps/goal_step.dart';
import 'steps/measure_step.dart';
import 'steps/pace_step.dart';
import 'steps/rhythm_step.dart';
import 'steps/safety_step.dart';
import 'widgets/choice_card.dart';

/// The name and result have their own pages; only these two collect data.
class ProfileSetupPage extends StatelessWidget {
  const ProfileSetupPage({required this.page, super.key});

  final int page;

  @override
  Widget build(BuildContext context) {
    return page == 0 ? const _BasicsPage() : const _RoutinePage();
  }
}

class _BasicsPage extends ConsumerWidget {
  const _BasicsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingControllerProvider);
    final draft = state.draft;
    final notifier = ref.read(onboardingControllerProvider.notifier);
    final today = ref.watch(onboardingNowProvider)();
    final birth = draft.birthDate ?? defaultBirthDate(today);
    final colors = context.appColors;
    final date = (DateFormat.yMMMd(
      localeNameOf(context),
    )..useNativeDigits = false).format(birth);
    return Column(
      key: const Key('onb-data-page-1'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        StepIntro(title: l10n.onbAboutTitle, subtitle: l10n.onbBasicsSubtitle),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  for (final sex in const <String>[
                    'MALE',
                    'FEMALE',
                  ]) ...<Widget>[
                    if (sex == 'FEMALE') const SizedBox(width: 10),
                    Expanded(
                      child: _CompactChoice(
                        key: Key('onb-sex-$sex'),
                        label: sex == 'MALE'
                            ? l10n.onbSexMale
                            : l10n.onbSexFemale,
                        icon: sex == 'MALE' ? Icons.male : Icons.female,
                        selected: draft.sex == sex,
                        onTap: () => notifier.selectSex(sex),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              _SummaryRow(
                key: const Key('onb-birth-date'),
                icon: Icons.cake_outlined,
                title: l10n.onbBirthDate,
                value:
                    '$date · ${l10n.onbAge(formatCount(context, ageInYears(birth, today)))}',
                onTap: () async {
                  final value = await showDatePicker(
                    context: context,
                    initialDate: birth,
                    firstDate: clampBirthDate(
                      DateTime.utc(today.year - 101),
                      today,
                    ),
                    lastDate: DateTime(today.year, today.month, today.day),
                    helpText: l10n.onbBirthDate,
                  );
                  if (value != null && context.mounted) {
                    notifier.setBirthDate(value);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _SectionHeading(
                title: l10n.onbMeasureTitle,
                explanation: l10n.onbBmiExplainBody,
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _MeasureValue(
                      key: const Key('onb-height'),
                      label: l10n.onbHeight,
                      value:
                          '${formatMeasure(context, draft.heightCm)} ${l10n.onbCm}',
                      onTap: () =>
                          showProfileDetails(context, OnboardingStep.measure),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MeasureValue(
                      key: const Key('onb-weight'),
                      label: l10n.onbWeight,
                      value:
                          '${formatMeasure(context, draft.weightKg)} ${l10n.onbKg}',
                      onTap: () =>
                          showProfileDetails(context, OnboardingStep.measure),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${l10n.onbBmi}: ${formatMeasure(context, bmiValue(heightCm: draft.heightCm, weightKg: draft.weightKg))}',
                style: TextStyle(color: colors.fg2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const GoalStep(compact: true),
        if (paceApplies(draft.goal)) ...<Widget>[
          const SizedBox(height: 12),
          AppCard(
            child: _SummaryRow(
              key: const Key('onb-open-pace'),
              icon: Icons.trending_up,
              title: l10n.editStepPace,
              value: draft.targetWeightKg == null || draft.weeklyRateKg == null
                  ? l10n.onbDetailsRequired
                  : '${formatMeasure(context, draft.targetWeightKg!)} ${l10n.onbKg} · ${l10n.onbPaceSummary(formatMeasure(context, draft.weeklyRateKg!))}',
              onTap: () => showProfileDetails(context, OnboardingStep.pace),
            ),
          ),
        ],
      ],
    );
  }
}

class _RoutinePage extends ConsumerWidget {
  const _RoutinePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(onboardingControllerProvider);
    final draft = state.draft;
    final separator = Localizations.localeOf(context).languageCode == 'ar'
        ? '، '
        : ', ';
    final selectedConditions = <String>[
      for (final condition
          in state.reference?.supportedConditions ?? <ConditionInfo>[])
        if (draft.conditionCodes.contains(condition.code)) condition.name,
    ];
    final healthValid = _healthDetailsValid(state);
    final healthSummary = draft.declinedConditions
        ? l10n.onbCareNone
        : selectedConditions.isEmpty
        ? l10n.onbChooseHealth
        : '${selectedConditions.join(separator)}${healthValid ? '' : ' · ${l10n.onbDetailsRequired}'}';
    final allergens = <String>[
      for (final allergen in state.reference?.allergens ?? <AllergenInfo>[])
        if (draft.allergens.containsKey(allergen.code)) allergen.name,
    ];
    return Column(
      key: const Key('onb-data-page-2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        StepIntro(
          title: l10n.onbRoutineTitle,
          subtitle: l10n.onbRoutineSubtitle,
        ),
        const SizedBox(height: 16),
        const ActivityStep(compact: true),
        const SizedBox(height: 12),
        const RhythmStep(compact: true),
        const SizedBox(height: 12),
        AppCard(
          borderColor: healthValid ? null : context.appColors.brand,
          child: _SummaryRow(
            key: const Key('onb-open-health'),
            icon: Icons.health_and_safety_outlined,
            title: l10n.editStepCare,
            value: healthSummary,
            onTap: () => showProfileDetails(context, OnboardingStep.care),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _SummaryRow(
                key: const Key('onb-open-allergy'),
                icon: Icons.no_food_outlined,
                title: l10n.editStepAllergy,
                value: allergens.isEmpty
                    ? l10n.onbNoAllergies
                    : allergens.join(separator),
                onTap: () =>
                    showProfileDetails(context, OnboardingStep.allergy),
              ),
              const Divider(height: 24),
              _SummaryRow(
                key: const Key('onb-open-cuisine'),
                icon: Icons.restaurant_outlined,
                title: l10n.editStepCuisine,
                value: draft.cuisines.isEmpty
                    ? l10n.onbCuisineAny
                    : draft.cuisines
                          .map((code) => cuisineLabel(l10n, code))
                          .join(separator),
                onTap: () =>
                    showProfileDetails(context, OnboardingStep.cuisine),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactChoice extends StatelessWidget {
  const _CompactChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? colors.brandSoft : colors.surface2,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? colors.brand : colors.line),
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, color: colors.brand),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle, size: 18, color: colors.brand),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MeasureValue extends StatelessWidget {
  const _MeasureValue({
    required this.label,
    required this.value,
    required this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface2,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: TextStyle(color: colors.fg2)),
              const SizedBox(height: 6),
              Text(
                value,
                style: colors.numeric.copyWith(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: <Widget>[
              Icon(icon, color: colors.brand),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(value, style: TextStyle(color: colors.fg2)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: colors.fg3),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.explanation});

  final String title;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context).onbHelp,
          onPressed: () =>
              showProfileExplanation(context, title: title, body: explanation),
          icon: const Icon(Icons.info_outline),
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
      ],
    );
  }
}

void showProfileExplanation(
  BuildContext context, {
  required String title,
  required String body,
}) {
  unawaited(
    showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(body),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context).editDone),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Details stay attached to the draft. Dismissing an unfinished sheet never
/// bypasses required health answers: both the page and submit validate them.
void showProfileDetails(BuildContext context, OnboardingStep section) {
  unawaited(
    showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ProfileDetailsSheet(section: section),
    ),
  );
}

class _ProfileDetailsSheet extends ConsumerStatefulWidget {
  const _ProfileDetailsSheet({required this.section});

  final OnboardingStep section;

  @override
  ConsumerState<_ProfileDetailsSheet> createState() =>
      _ProfileDetailsSheetState();
}

class _ProfileDetailsSheetState extends ConsumerState<_ProfileDetailsSheet> {
  final _anchors = <OnboardingStep, GlobalKey<State<StatefulWidget>>>{
    OnboardingStep.care: GlobalKey(),
    OnboardingStep.safety: GlobalKey(),
    OnboardingStep.fluid: GlobalKey(),
  };

  void _reveal(OnboardingStep step) {
    final target = _anchors[step]?.currentContext;
    if (target == null) return;
    unawaited(
      Scrollable.ensureVisible(
        target,
        alignment: 0,
        duration: animationsEnabled(context)
            ? const Duration(milliseconds: 240)
            : Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final state = ref.watch(onboardingControllerProvider);
    final l10n = AppLocalizations.of(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final missing = section == OnboardingStep.care
        ? _missingHealthDetail(state)
        : null;
    final valid = section == OnboardingStep.care
        ? _healthDetailsValid(state)
        : stepIsValid(section, state.draft);
    final body = switch (section) {
      OnboardingStep.measure => const MeasureStep(),
      OnboardingStep.goal => const GoalStep(),
      OnboardingStep.pace => const PaceStep(),
      OnboardingStep.activity => const ActivityStep(),
      OnboardingStep.care => _HealthDetails(anchors: _anchors),
      OnboardingStep.allergy => const AllergyStep(),
      OnboardingStep.cuisine => const CuisineStep(),
      OnboardingStep.rhythm => const RhythmStep(),
      OnboardingStep.safety => const SafetyStep(),
      OnboardingStep.fluid => const FluidStep(),
      OnboardingStep.about => const AboutStep(),
    };
    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SafeArea(
        child: SizedBox(
          key: Key('onb-details-${section.name}'),
          height: MediaQuery.sizeOf(context).height * 0.8,
          child: Column(
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  key: const Key('onb-details-close'),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: const Key('onb-details-scroll'),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: body,
                ),
              ),
              if (!valid && keyboardInset == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    l10n.onbDetailsRequired,
                    style: TextStyle(color: context.appColors.fg2),
                  ),
                ),
              if (missing != null && keyboardInset == 0)
                TextButton.icon(
                  key: const Key('onb-required-detail'),
                  onPressed: () => _reveal(missing),
                  icon: const Icon(Icons.info_outline),
                  label: Text(switch (missing) {
                    OnboardingStep.safety => l10n.editStepSafety,
                    OnboardingStep.fluid => l10n.editStepFluid,
                    _ => l10n.editStepCare,
                  }),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('onb-details-done'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 52),
                    ),
                    onPressed: valid ? () => Navigator.pop(context) : null,
                    child: Text(l10n.editDone),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _healthDetailsValid(OnboardingState state) {
  return _missingHealthDetail(state) == null;
}

OnboardingStep? _missingHealthDetail(OnboardingState state) {
  for (final step in state.steps) {
    if ((step == OnboardingStep.care ||
            step == OnboardingStep.safety ||
            step == OnboardingStep.fluid) &&
        !stepIsValid(step, state.draft)) {
      return step;
    }
  }
  return null;
}

class _HealthDetails extends ConsumerWidget {
  const _HealthDetails({required this.anchors});

  final Map<OnboardingStep, GlobalKey<State<StatefulWidget>>> anchors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final steps = ref.watch(onboardingControllerProvider).steps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KeyedSubtree(
          key: anchors[OnboardingStep.care],
          child: const CareStep(),
        ),
        if (steps.contains(OnboardingStep.safety)) ...<Widget>[
          const Divider(height: 32),
          KeyedSubtree(
            key: anchors[OnboardingStep.safety],
            child: const SafetyStep(),
          ),
        ],
        if (steps.contains(OnboardingStep.fluid)) ...<Widget>[
          const Divider(height: 32),
          KeyedSubtree(
            key: anchors[OnboardingStep.fluid],
            child: const FluidStep(),
          ),
        ],
      ],
    );
  }
}
