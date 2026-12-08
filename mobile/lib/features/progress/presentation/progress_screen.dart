import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/motion.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/emoji.dart';
import '../../../core/ui/glass.dart';
import '../../../core/ui/kit.dart';
import '../../../core/ui/rise_in.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/data/user_context.dart';
import '../../plan/domain/plan_dates.dart';
import '../../plan/presentation/offline_bar.dart';
import '../../plan/presentation/plan_format.dart';
import '../../today/presentation/today_screen.dart';
import '../../weight/presentation/weight_sheet.dart';
import '../data/badge_service.dart';
import '../data/progress_providers.dart';
import '../data/progress_repository.dart';
import '../domain/progress.dart';
import 'adaptive_card.dart';
import 'badges_section.dart';

/// The «تقدمي» tab (Decisions #276 to #282).
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

enum _Segment { report, weight, badges }

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  var _segment = _Segment.report;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  /// Badges come from the local tables, so they update offline too (#308).
  Future<void> _evaluateBadges() async {
    try {
      await ref.read(badgeServiceProvider).evaluate();
    } on Object {
      return;
    }
    if (mounted) {
      ref.invalidate(badgeBoardProvider);
    }
  }

  Future<void> _refresh() async {
    // Target grams, goal weight and sex live in memory only; after an
    // offline start they are loaded here too.
    if (ref.read(userContextProvider) == null) {
      unawaited(
        ref.read(userContextRefreshProvider)().catchError((Object _) {}),
      );
    }
    try {
      await ref.read(progressRepositoryProvider).refresh();
      if (mounted) {
        ref.read(planOfflineProvider.notifier).setOffline(false);
      }
      await _evaluateBadges();
    } on ProgressException catch (error) {
      if (mounted && error.network) {
        ref.read(planOfflineProvider.notifier).setOffline(true);
      }
    } on Object {
      // The cached report stays on screen.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return AppScaffold(
      key: const Key('progress-screen'),
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const OfflineBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: staggered(<Widget>[
                    Text(
                      l10n.tabProgress,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: colors.fg,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.uiProgressSubtitle,
                      style: TextStyle(color: colors.fg2),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<_Segment>(
                      key: const Key('progress-segments'),
                      showSelectedIcon: false,
                      segments: <ButtonSegment<_Segment>>[
                        ButtonSegment<_Segment>(
                          value: _Segment.report,
                          label: Text(l10n.progressSegReport),
                        ),
                        ButtonSegment<_Segment>(
                          value: _Segment.weight,
                          label: Text(l10n.progressSegWeight),
                        ),
                        ButtonSegment<_Segment>(
                          value: _Segment.badges,
                          label: Text(l10n.progressSegBadges),
                        ),
                      ],
                      selected: <_Segment>{_segment},
                      onSelectionChanged: (Set<_Segment> value) {
                        setState(() => _segment = value.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    switch (_segment) {
                      _Segment.report => const _ReportSection(),
                      _Segment.weight => const _WeightSection(),
                      _Segment.badges => const BadgesSection(),
                    },
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Latin digits like the rest of the app (K.4).
String _dayMonth(BuildContext context, DateTime date) {
  return (DateFormat(
    'd MMMM',
    Localizations.localeOf(context).toString(),
  )..useNativeDigits = false).format(date);
}

class _ReportSection extends ConsumerWidget {
  const _ReportSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final report = ref.watch(weekReportProvider);
    final dates = ref.watch(weekDatesProvider);
    final offset = ref.watch(weekOffsetProvider);
    final user = ref.watch(userContextProvider);
    final general = user != null && !user.eligible;
    return Column(
      key: const Key('progress-report'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            IconButton(
              key: const Key('week-prev'),
              tooltip: l10n.weekPrev,
              onPressed: offset >= maxWeeksBack
                  ? null
                  : () => ref.read(weekOffsetProvider.notifier).older(),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                l10n.weekRange(
                  _dayMonth(context, dates.first),
                  _dayMonth(context, dates.last),
                ),
                key: const Key('week-range'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: const Key('week-next'),
              tooltip: l10n.weekNext,
              onPressed: offset == 0
                  ? null
                  : () => ref.read(weekOffsetProvider.notifier).newer(),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (report.empty) ...<Widget>[
          _EmptyWeek(colors: colors),
          const SizedBox(height: 12),
          _Cards(report: report),
        ] else ...<Widget>[
          if (!general && report.ratio != null)
            _HeroRing(report: report, sex: user?.sex),
          const SizedBox(height: 12),
          _Cards(report: report),
          const SizedBox(height: 12),
          _CaloriesCard(report: report, general: general),
          if (report.macros != null) ...<Widget>[
            const SizedBox(height: 12),
            _EnergyCard(macros: report.macros!),
            const SizedBox(height: 12),
            _MacrosCard(macros: report.macros!),
          ],
          const SizedBox(height: 12),
          _MealsWeekCard(report: report, general: general),
          if (report.exceeded != null) ...<Widget>[
            const SizedBox(height: 12),
            _ExceededCard(summary: report.exceeded!),
          ],
        ],
        const SizedBox(height: 12),
        const _MonthCalendar(),
      ],
    );
  }
}

BoxDecoration _card(AppColors colors) {
  return softGlassSurfaceDecoration(colors, radius: cardRadius);
}

class _EmptyWeek extends StatelessWidget {
  const _EmptyWeek({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const Key('progress-empty-week'),
      padding: const EdgeInsets.all(24),
      decoration: _card(colors),
      child: Column(
        children: <Widget>[
          Icon(Icons.insights_outlined, size: 56, color: colors.brand),
          const SizedBox(height: 12),
          Text(l10n.emptyWeek, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('progress-go-today'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => context.go('/today'),
            child: Text(l10n.emptyWeekAction),
          ),
        ],
      ),
    );
  }
}

class _HeroRing extends StatelessWidget {
  const _HeroRing({required this.report, required this.sex});

  final WeekReport report;
  final String? sex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ratio = report.ratio ?? 0;
    final percent = (ratio * 100).round();
    final (String headline, String emoji) = switch (report.headline) {
      WeekHeadline.excellent => (l10n.headlineExcellent, 'star-struck'),
      WeekHeadline.good => (l10n.headlineGood, 'sparkles'),
      _ => (l10n.headlineFresh, 'seedling'),
    };
    return GradientHero(
      key: const Key('progress-ring'),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: <Widget>[
          Semantics(
            label: l10n.adherenceRing(formatWhole(context, percent)),
            child: RingPercent(
              value: ratio,
              color: Colors.white,
              track: const Color(0x40FFFFFF),
              size: 100,
              stroke: 11,
              center: Text(
                '${formatWhole(context, percent)}%',
                key: const Key('progress-ring-value'),
                style: const TextStyle(
                  fontFamily: 'Readex Pro',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.adherenceThisWeek,
                  style: const TextStyle(color: Color(0xE6FFFFFF)),
                ),
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        headline,
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Emoji(emoji, size: 24),
                  ],
                ),
                Text(
                  l10n.weekAchievedOf(
                    formatWhole(context, report.achieved),
                    formatWhole(context, report.counted),
                    sex == 'FEMALE' ? 'female' : 'other',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xE6FFFFFF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({required this.report});

  final WeekReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final best = report.bestDay;
    final missed = report.mostMissed;
    final water = report.waterAverageMl;
    // Both cards show as soon as one day is logged; before that they hold
    // a friendly placeholder (P2e).
    final cards = <Widget>[
      _InfoCard(
        key: Key(best == null ? 'card-best-day-empty' : 'card-best-day'),
        emoji: 'trophy',
        tint: colors.fat,
        title: l10n.bestDayTitle,
        muted: best == null,
        body: best == null
            ? l10n.bestDayPlaceholder
            : l10n.bestDayBody(
                formatWeekday(context, dateFromIso(best.day.date)),
                formatWhole(context, best.percentOfTarget),
              ),
      ),
      _InfoCard(
        key: Key(
          missed != null
              ? 'card-most-missed'
              : (report.empty
                    ? 'card-most-missed-empty'
                    : (report.achieved > 0
                          ? 'card-most-missed-none'
                          : 'card-most-missed-partial')),
        ),
        emoji: 'leafy-green',
        tint: colors.fiber,
        title: l10n.mostMissedTitle,
        muted: missed == null && report.empty,
        body: missed != null
            ? l10n.mostMissedBody(
                formatWhole(context, missed.days),
                nutrientAmountText(
                  context,
                  l10n,
                  missed.nutrient,
                  missed.averageMinimum,
                ),
                nutrientName(l10n, missed.nutrient),
                nutrientAmountText(
                  context,
                  l10n,
                  missed.nutrient,
                  missed.averageTotal,
                ),
              )
            // «Nothing missing, nice!» only after a full day: a partly
            // logged day has no gaps to judge yet, so it must not praise.
            : (report.empty
                  ? l10n.mostMissedPlaceholder
                  : (report.achieved > 0
                        ? l10n.mostMissedNone
                        : l10n.mostMissedPartial)),
      ),
      if (water != null)
        _InfoCard(
          key: const Key('card-water'),
          emoji: 'droplet',
          tint: colors.water,
          title: l10n.waterAvgTitle,
          body: l10n.waterAvgBody(formatWhole(context, water)),
        ),
    ];
    return Column(
      children: <Widget>[
        for (final card in cards)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: card),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.emoji,
    required this.tint,
    required this.title,
    required this.body,
    this.muted = false,
    super.key,
  });

  final String emoji;
  final Color tint;
  final String title;
  final String body;

  /// A placeholder: lighter text, no bold figure.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      tint: tint,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          EmojiTile(emoji, size: 46, emojiSize: 28, tint: tint),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: TextStyle(fontSize: 13, color: colors.fg3)),
                Text(
                  body,
                  style: muted
                      ? TextStyle(color: colors.fg2)
                      : const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Color _toneColor(AppColors colors, DayTone tone) {
  return switch (tone) {
    DayTone.achieved => colors.ok,
    DayTone.partial => colors.part,
    DayTone.notAchieved => colors.miss,
    DayTone.none => colors.line,
  };
}

class _CaloriesCard extends StatelessWidget {
  const _CaloriesCard({required this.report, required this.general});

  final WeekReport report;
  final bool general;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final summary = l10n.caloriesChartSummary(
      <String>[
        for (final bar in report.bars)
          '${formatShortDay(context, dateFromIso(bar.date))} '
              '${bar.kcal == null ? l10n.legendNone : formatWhole(context, bar.kcal!)}',
      ].join('، '),
    );
    return Container(
      key: const Key('progress-calories'),
      padding: const EdgeInsets.all(16),
      decoration: _card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.caloriesChartTitle,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Semantics(
            label: summary,
            excludeSemantics: true,
            child: SizedBox(
              key: const Key('progress-calories-chart'),
              height: 140,
              child: CustomPaint(
                painter: _BarsPainter(
                  bars: report.bars,
                  target: general ? null : report.targetKcal,
                  colorOf: (DayTone tone) =>
                      general ? colors.line : _toneColor(colors, tone),
                  line: colors.fg2,
                  rtl: rtl,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              // A Row already runs from the start side, like the painter.
              for (final bar in report.bars)
                Expanded(
                  child: Text(
                    formatShortDay(context, dateFromIso(bar.date)),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: <Widget>[
              _Legend(color: colors.ok, label: l10n.legendAchieved),
              _Legend(color: colors.part, label: l10n.legendPartial),
              _Legend(color: colors.miss, label: l10n.legendNot),
              _Legend(color: colors.line, label: l10n.legendNone),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

/// Seven bars, in reading order (the first date at the start side).
class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.bars,
    required this.target,
    required this.colorOf,
    required this.line,
    required this.rtl,
  });

  final List<WeekBar> bars;
  final double? target;
  final Color Function(DayTone tone) colorOf;
  final Color line;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    var top = target ?? 0;
    for (final bar in bars) {
      top = math.max(top, bar.kcal ?? 0);
    }
    if (top <= 0) {
      top = 1;
    }
    top *= 1.15;
    final slot = size.width / bars.length;
    final width = slot * 0.55;
    for (var index = 0; index < bars.length; index++) {
      final bar = bars[index];
      final position = rtl ? bars.length - 1 - index : index;
      final left = position * slot + (slot - width) / 2;
      final value = bar.kcal ?? 0;
      final height = value <= 0 ? 4.0 : size.height * value / top;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, size.height - height, width, height),
          const Radius.circular(6),
        ),
        Paint()..color = colorOf(bar.tone),
      );
    }
    final goal = target;
    if (goal != null && goal > 0) {
      final y = size.height - size.height * goal / top;
      final paint = Paint()
        ..color = line
        ..strokeWidth = 1.5;
      for (var x = 0.0; x < size.width; x += 10) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 5, size.width), y),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter oldDelegate) {
    return oldDelegate.bars != bars || oldDelegate.target != target;
  }
}

class _MacrosCard extends ConsumerWidget {
  const _MacrosCard({required this.macros});

  final MacroAverages macros;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final target = ref.watch(userContextProvider)?.target;
    Widget row(String label, double value, double? goal, Color color) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: Text(label)),
                Text(
                  goal == null
                      ? '${formatWhole(context, value)} ${l10n.mealServing('').trim()}'
                      : l10n.macroValue(
                          formatWhole(context, value),
                          formatWhole(context, goal),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: goal == null || goal <= 0
                  ? 0
                  : (value / goal).clamp(0, 1).toDouble(),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: color,
              backgroundColor: colors.line,
            ),
          ],
        ),
      );
    }

    return Container(
      key: const Key('progress-macros'),
      padding: const EdgeInsets.all(16),
      decoration: _card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.macrosTitle,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          row(
            l10n.nutrientProtein,
            macros.proteinG,
            target?.proteinG,
            colors.protein,
          ),
          row(l10n.nutrientCarbs, macros.carbG, target?.carbG, colors.carb),
          row(l10n.nutrientFat, macros.fatG, target?.fatG, colors.fat),
        ],
      ),
    );
  }
}

/// «توزيع طاقتك»: the share of eaten energy from protein, carbohydrate and
/// fat (week averages from the server) against the same shares of the
/// target grams.
class _EnergyCard extends ConsumerWidget {
  const _EnergyCard({required this.macros});

  final MacroAverages macros;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final eaten = energySplit(
      proteinG: macros.proteinG,
      carbG: macros.carbG,
      fatG: macros.fatG,
    );
    final target = ref.watch(userContextProvider)?.target;
    final protein = target?.proteinG;
    final carb = target?.carbG;
    final fat = target?.fatG;
    final goal = protein == null || carb == null || fat == null
        ? null
        : energySplit(proteinG: protein, carbG: carb, fatG: fat);
    if (eaten == null) {
      return const SizedBox.shrink();
    }
    String pct(double share) => formatWhole(context, share * 100);
    String describe(EnergySplit split) {
      return <String>[
        l10n.energyShare(l10n.nutrientProtein, pct(split.protein)),
        l10n.energyShare(l10n.nutrientCarbs, pct(split.carb)),
        l10n.energyShare(l10n.nutrientFat, pct(split.fat)),
      ].join(' · ');
    }

    Widget bar(String label, EnergySplit split, Key key) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(label, style: TextStyle(fontSize: 12.5, color: colors.fg3)),
            const SizedBox(height: 6),
            Semantics(
              label: '$label: ${describe(split)}',
              child: ClipRRect(
                key: key,
                borderRadius: BorderRadius.circular(9),
                child: SizedBox(
                  height: 14,
                  child: Row(
                    children: <Widget>[
                      for (final (share, color) in <(double, Color)>[
                        (split.protein, colors.protein),
                        (split.carb, colors.carb),
                        (split.fat, colors.fat),
                      ])
                        Expanded(
                          flex: math.max(1, (share * 1000).round()),
                          // A child so the box fills the bar's height.
                          child: ColoredBox(
                            color: color,
                            child: const SizedBox.expand(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              describe(split),
              style: TextStyle(fontSize: 12, color: colors.fg2),
            ),
          ],
        ),
      );
    }

    return Container(
      key: const Key('progress-energy'),
      padding: const EdgeInsets.all(16),
      decoration: _card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.energyTitle,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          bar(l10n.energyEaten, eaten, const Key('energy-eaten')),
          if (goal != null)
            bar(l10n.energyTarget, goal, const Key('energy-target')),
        ],
      ),
    );
  }
}

/// Plan meals eaten, skipped («لم آكلها») and not logged this week, and the
/// logged days that stayed within every health limit.
class _MealsWeekCard extends StatelessWidget {
  const _MealsWeekCard({required this.report, required this.general});

  final WeekReport report;
  final bool general;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final meals = report.meals;
    Widget stat(String key, String label, int value, Color color) {
      return Expanded(
        child: Container(
          key: Key(key),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: mixColor(color, 0.12, colors.surface),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: <Widget>[
              Text(
                formatWhole(context, value),
                style: colors.numeric.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colors.fg,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: colors.fg2),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      key: const Key('progress-meals-week'),
      padding: const EdgeInsets.all(16),
      decoration: _card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.mealsWeekTitle,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (!general && meals.planned > 0) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                stat('meals-eaten', l10n.mealsEaten, meals.eaten, colors.ok),
                const SizedBox(width: 8),
                stat(
                  'meals-skipped',
                  l10n.mealsSkipped,
                  meals.skipped,
                  colors.part,
                ),
                const SizedBox(width: 8),
                stat(
                  'meals-not-logged',
                  l10n.mealsNotLogged,
                  meals.notLogged,
                  colors.miss,
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              const Emoji('check-mark-button', size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.withinLimitsDays(
                    formatWhole(context, report.withinLimitsDays),
                    formatWhole(context, report.loggedDays),
                  ),
                  key: const Key('within-limits'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExceededCard extends StatelessWidget {
  const _ExceededCard({required this.summary});

  final ExceededSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Container(
      key: const Key('progress-exceeded'),
      padding: const EdgeInsets.all(16),
      decoration: _card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.exceededTitle(formatWhole(context, summary.days)),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          for (final limit in summary.limits)
            Text(
              l10n.exceededLine(
                nutrientAmountText(context, l10n, limit.nutrient, limit.limit),
                nutrientName(l10n, limit.nutrient),
                limit.total == null
                    ? '—'
                    : nutrientAmountText(
                        context,
                        l10n,
                        limit.nutrient,
                        limit.total!,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MonthCalendar extends ConsumerWidget {
  const _MonthCalendar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final today = dateOnly(ref.watch(planClockProvider)());
    final days =
        ref.watch(monthDaysProvider).asData?.value ??
        const <String, AdherenceDay>{};
    final streak = ref.watch(streakProvider).asData?.value;
    final first = DateTime(today.year, today.month);
    final count = DateTime(today.year, today.month + 1, 0).day;
    // Saturday-first weeks, as in the region; lead blanks before day 1.
    final lead = (first.weekday + 1) % 7;
    final locale = Localizations.localeOf(context).toString();
    final cells = <Widget>[
      for (var blank = 0; blank < lead; blank++) const SizedBox.shrink(),
      for (var day = 1; day <= count; day++)
        _DayCell(
          date: DateTime(today.year, today.month, day),
          today: today,
          adherence: days[isoDate(DateTime(today.year, today.month, day))],
        ),
    ];
    return Container(
      key: const Key('progress-calendar'),
      padding: const EdgeInsets.all(16),
      decoration: _card(colors),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  (DateFormat.yMMMM(
                    locale,
                  )..useNativeDigits = false).format(first),
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (streak != null && streak > 0)
                Text(
                  l10n.calendarStreak(formatWhole(context, streak)),
                  key: const Key('progress-streak'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              // Saturday first, matching the grid below.
              for (var offset = 0; offset < 7; offset++)
                Expanded(
                  child: Text(
                    formatShortDay(context, DateTime(2026, 10, 24 + offset)),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: colors.fg2),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            children: cells,
          ),
        ],
      ),
    );
  }
}

class _DayCell extends ConsumerWidget {
  const _DayCell({
    required this.date,
    required this.today,
    required this.adherence,
  });

  final DateTime date;
  final DateTime today;
  final AdherenceDay? adherence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final future = date.isAfter(today);
    final isToday = date == today;
    final tone = toneOf(adherence);
    final hasData =
        adherence != null &&
        (adherence!.logged || adherence!.planItemsTotal > 0);
    final cell = Container(
      key: Key('cal-${isoDate(date)}'),
      decoration: BoxDecoration(
        color: future || tone == DayTone.none
            ? Colors.transparent
            : _toneColor(colors, tone).withValues(alpha: 0.85),
        shape: BoxShape.circle,
        border: isToday ? Border.all(color: colors.brand, width: 2) : null,
      ),
      alignment: Alignment.center,
      child: Text(
        future ? '' : formatWhole(context, date.day),
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
    if (future || !hasData || isToday) {
      return cell;
    }
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () => unawaited(openPlanDay(context, ref, date)),
      child: cell,
    );
  }
}

class _WeightSection extends ConsumerWidget {
  const _WeightSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final summary = ref.watch(weightSummaryProvider);
    final days = ref.watch(weightRangeProvider);
    final change = summary.change;
    String kg(double value) =>
        l10n.weightKgValue(formatFixed(context, value, 1));
    return Column(
      key: const Key('progress-weight'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            _Tile(
              key: const Key('weight-tile-start'),
              label: l10n.weightStart,
              value: summary.start == null ? '—' : kg(summary.start!.weightKg),
            ),
            const SizedBox(width: 8),
            _Tile(
              key: const Key('weight-tile-now'),
              label: l10n.weightNow,
              value: summary.latest == null
                  ? '—'
                  : kg(summary.latest!.weightKg),
            ),
            const SizedBox(width: 8),
            _Tile(
              key: const Key('weight-tile-goal'),
              label: summary.maintenance
                  ? l10n.weightMaintain
                  : l10n.weightGoal,
              value: summary.maintenance
                  ? (summary.latest == null
                        ? '—'
                        : kg(summary.latest!.weightKg))
                  : (summary.targetKg == null ? '—' : kg(summary.targetKg!)),
            ),
          ],
        ),
        if (change != null) ...<Widget>[
          const SizedBox(height: 8),
          Center(
            child: Chip(
              key: const Key('weight-change'),
              label: Text(signedKg(context, l10n, change)),
            ),
          ),
        ],
        const SizedBox(height: 12),
        SegmentedButton<int>(
          key: const Key('weight-range'),
          showSelectedIcon: false,
          segments: <ButtonSegment<int>>[
            ButtonSegment<int>(
              value: 30,
              label: Text(l10n.weightDays(formatWhole(context, 30))),
            ),
            ButtonSegment<int>(
              value: 90,
              label: Text(l10n.weightDays(formatWhole(context, 90))),
            ),
          ],
          selected: <int>{days},
          onSelectionChanged: (Set<int> value) {
            ref.read(weightRangeProvider.notifier).set(value.first);
          },
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _card(colors),
          // From the first weight the chart shows the point and the goal
          // line (P2e); the hint stays until there is a trend to draw.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (summary.points.isNotEmpty) _WeightChart(summary: summary),
              if (!summary.enough)
                Padding(
                  key: const Key('weight-few-points'),
                  padding: EdgeInsets.symmetric(
                    vertical: summary.points.isEmpty ? 24 : 8,
                  ),
                  child: Text(
                    l10n.weightFewPoints,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const AdaptiveCard(),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('weight-log-today'),
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => unawaited(showWeightSheet(context)),
          child: Text(l10n.weightLogToday),
        ),
      ],
    );
  }
}

/// «−1.5 كغ» with left-to-right marks so the sign stays first in RTL.
String signedKg(BuildContext context, AppLocalizations l10n, double change) {
  final lrm = String.fromCharCode(0x200E);
  final sign = change > 0 ? '+' : (change < 0 ? '−' : '');
  final value = formatFixed(context, change.abs(), 1);
  return l10n.weightKgValue('$lrm$sign$value$lrm');
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: _card(colors),
        child: Column(
          children: <Widget>[
            Text(label, style: TextStyle(color: colors.fg2)),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.summary});

  final WeightSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final points = summary.points;
    final animate = animationsEnabled(context);
    var low = points.map((p) => p.weightKg).reduce(math.min);
    var high = points.map((p) => p.weightKg).reduce(math.max);
    final goal = summary.targetKg;
    if (goal != null) {
      low = math.min(low, goal);
      high = math.max(high, goal);
    }
    final ticks = axisTicks(low, high);
    final first = points.first.date;
    final last = points.last.date;
    final span = last.difference(first).inDays;
    // One label per distinct date: a single weigh-in shows its date once,
    // not «1 Nov» three times (P2z).
    final axisDates = <DateTime>[
      first,
      if (span >= 2) first.add(Duration(days: span ~/ 2)),
      if (span >= 1) last,
    ];
    final chart = SizedBox(
      key: Key(animate ? 'weight-chart-animated' : 'weight-chart-static'),
      height: 180,
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              builder: (BuildContext context, double t, Widget? child) {
                return CustomPaint(
                  painter: _LinePainter(
                    points: points,
                    ticks: ticks,
                    goal: goal,
                    t: t,
                    line: colors.brand,
                    grid: colors.line,
                    label: colors.fg2,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                );
              },
            )
          : CustomPaint(
              painter: _LinePainter(
                points: points,
                ticks: ticks,
                goal: goal,
                t: 1,
                line: colors.brand,
                grid: colors.line,
                label: colors.fg2,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          label: l10n.weightChartSummary(
            formatWhole(context, points.length),
            formatFixed(context, points.first.weightKg, 1),
            formatFixed(context, points.last.weightKg, 1),
          ),
          excludeSemantics: true,
          child: chart,
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            for (final date in axisDates)
              Text(
                formatMonthDay(context, date),
                key: Key('weight-axis-${date.toIso8601String()}'),
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
      ],
    );
  }
}

/// Weight line with a soft area, a dashed goal line and the last point.
/// Time runs from the start side to the end side. No projection is drawn.
class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.points,
    required this.ticks,
    required this.goal,
    required this.t,
    required this.line,
    required this.grid,
    required this.label,
    required this.rtl,
  });

  final List<WeightPointView> points;
  final List<double> ticks;
  final double? goal;
  final double t;
  final Color line;
  final Color grid;
  final Color label;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const axis = 36.0;
    final plotWidth = size.width - axis;
    final low = ticks.first;
    final high = ticks.last;
    final span = high - low <= 0 ? 1 : high - low;
    final start = points.first.date;
    final days = math.max(1, points.last.date.difference(start).inDays);
    double yOf(double value) =>
        size.height - (value - low) / span * size.height;
    double xOf(DateTime date) {
      final share = date.difference(start).inDays / days;
      final x = share * plotWidth;
      return rtl ? plotWidth - x : axis + x;
    }

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final tick in ticks) {
      final y = yOf(tick);
      canvas.drawLine(
        Offset(rtl ? 0 : axis, y),
        Offset(rtl ? plotWidth : size.width, y),
        gridPaint,
      );
      final text = TextPainter(
        text: TextSpan(
          text: tick == tick.roundToDouble()
              ? tick.toStringAsFixed(0)
              : tick.toStringAsFixed(1),
          style: TextStyle(color: label, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(rtl ? plotWidth + 4 : 0, y - text.height / 2));
    }

    final target = goal;
    if (target != null) {
      final y = yOf(target);
      final dash = Paint()
        ..color = label
        ..strokeWidth = 1.5;
      final from = rtl ? 0.0 : axis;
      final to = rtl ? plotWidth : size.width;
      for (var x = from; x < to; x += 10) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 5, to), y), dash);
      }
    }

    final shown = math.max(2, (points.length * t).ceil());
    final visible = points.take(math.min(shown, points.length)).toList();
    final path = Path();
    for (var index = 0; index < visible.length; index++) {
      final point = Offset(
        xOf(visible[index].date),
        yOf(visible[index].weightKg),
      );
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    final area = Path.from(path)
      ..lineTo(xOf(visible.last.date), size.height)
      ..lineTo(xOf(visible.first.date), size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = line.withValues(alpha: 0.12));
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    if (t >= 1) {
      final last = points.last;
      canvas.drawCircle(
        Offset(xOf(last.date), yOf(last.weightKg)),
        5,
        Paint()..color = line,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.points != points ||
        oldDelegate.goal != goal;
  }
}
