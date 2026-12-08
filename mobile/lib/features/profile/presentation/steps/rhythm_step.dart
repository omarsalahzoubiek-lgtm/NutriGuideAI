import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/emoji.dart';
import '../../../../core/ui/kit.dart';
import '../../../../core/ui/rise_in.dart';
import '../../domain/clock_time.dart';
import '../../domain/meal_windows.dart';
import '../onboarding_controller.dart';
import '../widgets/choice_card.dart';

class RhythmStep extends ConsumerWidget {
  const RhythmStep({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingControllerProvider).draft;
    final notifier = ref.read(onboardingControllerProvider.notifier);
    final sex = draft.sex ?? 'other';
    final windows = suggestedMealWindows(
      wakeMinutes: draft.wakeMinutes,
      sleepMinutes: draft.sleepMinutes,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (compact)
          ExplainTile(title: l10n.editStepRhythm, body: l10n.onbRhythmSubtitle)
        else
          RiseIn(
            index: 0,
            child: StepIntro(
              title: l10n.onbRhythmTitle(sex),
              subtitle: l10n.onbRhythmSubtitle,
            ),
          ),
        SizedBox(height: compact ? 6 : 16),
        Row(
          children: <Widget>[
            Expanded(
              child: _ClockCard(
                key: const Key('onb-wake-time'),
                emoji: 'sunrise',
                label: l10n.onbWake,
                minutes: draft.wakeMinutes,
                onPressed: () => _pickTime(
                  context,
                  draft.wakeMinutes,
                  l10n.onbWake,
                  notifier.setWakeTime,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ClockCard(
                key: const Key('onb-sleep-time'),
                emoji: 'crescent-moon',
                label: l10n.onbSleep,
                minutes: draft.sleepMinutes,
                onPressed: () => _pickTime(
                  context,
                  draft.sleepMinutes,
                  l10n.onbSleep,
                  notifier.setSleepTime,
                ),
              ),
            ),
          ],
        ),
        if (draft.wakeMinutes == draft.sleepMinutes) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            l10n.onbDifferentTimes,
            key: const Key('onb-rhythm-error'),
            style: TextStyle(color: context.appColors.danger),
          ),
        ],
        if (!compact) ...<Widget>[
          const SizedBox(height: 14),
          Text(
            l10n.onbSuggestedDay,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final window in windows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: <Widget>[
                  Emoji(_slotEmoji(window.slot), size: 24),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_slotLabel(l10n, window.slot))),
                  Text(
                    l10n.onbWindow(
                      formatClock(window.startMinutes),
                      formatClock(window.endMinutes),
                    ),
                    style: context.appColors.numeric.copyWith(
                      color: context.appColors.fg2,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
    return compact ? AppCard(child: content) : content;
  }
}

Future<void> _pickTime(
  BuildContext context,
  int minutes,
  String label,
  ValueChanged<int> onChanged,
) async {
  final value = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    helpText: label,
  );
  if (value != null && context.mounted) {
    onChanged(value.hour * 60 + value.minute);
  }
}

class _ClockCard extends StatelessWidget {
  const _ClockCard({
    required this.emoji,
    required this.label,
    required this.minutes,
    required this.onPressed,
    super.key,
  });

  final String emoji;
  final String label;
  final int minutes;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 96),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        side: BorderSide(color: colors.line),
        foregroundColor: colors.fg,
      ),
      child: Column(
        children: <Widget>[
          Emoji(emoji, size: 24),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            formatClock(minutes),
            style: colors.numeric.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

String _slotEmoji(String slot) {
  return switch (slot) {
    'BREAKFAST' => 'sunrise',
    'LUNCH' => 'sun',
    'SNACK' => 'red-apple',
    _ => 'crescent-moon',
  };
}

String _slotLabel(AppLocalizations l10n, String slot) {
  return switch (slot) {
    'BREAKFAST' => l10n.onbBreakfast,
    'LUNCH' => l10n.onbLunch,
    'SNACK' => l10n.onbSnack,
    _ => l10n.onbDinner,
  };
}
