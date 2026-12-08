import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/kit.dart';
import '../../plan/presentation/plan_format.dart';
import '../domain/water.dart';
import 'water_quick_add.dart';

/// Today's main water surface logs water; the named history action opens
/// the existing detail screen. Both read and write the same water source.
class TodayWaterCard extends StatelessWidget {
  const TodayWaterCard({required this.water, super.key});

  final WaterView water;

  void _openHistory(BuildContext context) {
    unawaited(context.push('/today/water'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final total = l10n.waterAmountMl(formatWhole(context, water.totalMl));
    final goal = water.goalMl;
    final goalText = goal == null
        ? l10n.waterTotalOnly
        : '${water.requiresClinician ? l10n.waterDoctorGoal : l10n.waterTodayGoal}: '
              '${l10n.waterAmountMl(formatWhole(context, goal))}';
    final clinician = water.mode == WaterGoalMode.clinician;
    final semantics = <String>[
      l10n.quickWater,
      total,
      goalText,
      if (water.provisional) l10n.provisionalNote,
    ].join(', ');
    return AppCard(
      key: const Key('water-card'),
      tint: colors.water,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 8, 0),
            child: Row(
              children: <Widget>[
                Icon(Icons.water_drop_rounded, color: colors.water, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.tabWater,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  key: const Key('today-water-history'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    foregroundColor: colors.fg2,
                  ),
                  onPressed: () => _openHistory(context),
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: Text(l10n.waterHistory),
                ),
              ],
            ),
          ),
          if (clinician)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    l10n.waterClinicianTitle,
                    style: TextStyle(color: colors.fg2),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    key: const Key('today-water-clinician-goal'),
                    onPressed: () => _openHistory(context),
                    child: Text(l10n.waterClinicianAction),
                  ),
                ],
              ),
            )
          else
            WaterQuickAddButton(
              key: const Key('today-water-add'),
              semanticsLabel: semantics,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(cardRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                total,
                                key: const Key('today-water-total'),
                                style: colors.numeric.copyWith(
                                  fontSize: 27,
                                  fontWeight: FontWeight.w700,
                                  color: colors.fg,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                goalText,
                                key: const Key('today-water-goal'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.fg2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (goal != null) ...<Widget>[
                          const SizedBox(width: 10),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.surface.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Text(
                                '${formatWhole(context, water.progress * 100)}%',
                                key: const Key('today-water-percent'),
                                style: colors.numeric.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: colors.fg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (goal != null) ...<Widget>[
                      const SizedBox(height: 12),
                      TintBar(
                        key: const Key('today-water-progress'),
                        value: water.progress,
                        color: colors.water,
                        height: 8,
                      ),
                    ],
                    if (water.provisional) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        l10n.provisionalNote,
                        key: const Key('today-water-provisional'),
                        style: TextStyle(fontSize: 12, color: colors.fg2),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _LogWaterLabel(label: l10n.quickWater),
                    const SizedBox(height: 8),
                    Text(
                      l10n.waterCardGestureHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: colors.fg2),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Visual action inside the larger logging surface, with one gesture target
/// and one accessibility node rather than competing nested buttons.
class _LogWaterLabel extends StatelessWidget {
  const _LogWaterLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? colors.water : Color.lerp(colors.water, colors.fg, 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.add_rounded,
                size: 22,
                color: dark ? colors.bg : colors.surface,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: dark ? colors.bg : colors.surface,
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
