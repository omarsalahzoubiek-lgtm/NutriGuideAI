import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/kit.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/presentation/plan_format.dart';
import '../data/health_providers.dart';
import '../domain/reading.dart';
import 'reading_labels.dart';
import 'readings_screen.dart';

enum ChartRange { week, month }

typedef ChartQuery = ({ReadingKind kind, ChartRange range});

final readingChartProvider = FutureProvider.autoDispose
    .family<List<ReadingDay>, ChartQuery>((ref, ChartQuery query) {
      ref.watch(readingsProvider(query.kind));
      final today = ref.watch(planClockProvider)();
      final days = query.range == ChartRange.week ? 7 : 30;
      return ref
          .watch(healthRepositoryProvider)
          .chartDays(
            query.kind,
            today.subtract(Duration(days: days - 1)),
            today,
          );
    });

/// The readings of a week or a month over the day's sodium or carbs.
class ReadingsChartScreen extends ConsumerStatefulWidget {
  const ReadingsChartScreen({
    this.initialKind = ReadingKind.bloodPressure,
    super.key,
  });

  final ReadingKind initialKind;

  @override
  ConsumerState<ReadingsChartScreen> createState() =>
      _ReadingsChartScreenState();
}

class _ReadingsChartScreenState extends ConsumerState<ReadingsChartScreen> {
  late ReadingKind _kind = widget.initialKind;
  var _range = ChartRange.week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final days = ref.watch(readingChartProvider((kind: _kind, range: _range)));
    final bp = _kind == ReadingKind.bloodPressure;
    return AppScaffold(
      key: const Key('readings-chart-screen'),
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.chartTitle), backgroundColor: colors.bg),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 18, 24),
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 8,
            children: <Widget>[
              SegToggle<ReadingKind>(
                key: const Key('chart-kind'),
                options: <(ReadingKind, String)>[
                  (ReadingKind.bloodPressure, l10n.healthBp),
                  (ReadingKind.glucose, l10n.healthGlucose),
                ],
                value: _kind,
                onChanged: (ReadingKind kind) => setState(() => _kind = kind),
              ),
              SegToggle<ChartRange>(
                key: const Key('chart-range'),
                options: <(ChartRange, String)>[
                  (ChartRange.week, l10n.chartWeek),
                  (ChartRange.month, l10n.chartMonth),
                ],
                value: _range,
                onChanged: (ChartRange range) => setState(() => _range = range),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppCard(
            child: switch (days) {
              AsyncData(:final value) => _ChartBody(kind: _kind, days: value),
              AsyncError() => SizedBox(
                height: 120,
                child: Center(child: Text(l10n.failureGeneric)),
              ),
              _ => const SizedBox(
                height: 260,
                child: Center(child: CircularProgressIndicator()),
              ),
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: <Widget>[
              _Legend(
                color: bp ? colors.protein : colors.carb,
                label: bp ? l10n.chartSystolic : l10n.readingGlucose,
              ),
              if (bp) _Legend(color: colors.signal, label: l10n.chartDiastolic),
              _Legend(
                color: colors.ok.withValues(alpha: 0.35),
                label: l10n.chartTargetBand,
              ),
              _Legend(
                color: colors.fg3.withValues(alpha: 0.45),
                label: bp ? l10n.chartSodium : l10n.chartCarbs,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.chartIntakeNote,
            style: TextStyle(fontSize: 13, color: colors.fg3),
          ),
          const SizedBox(height: 14),
          InsightsCard(kind: _kind),
        ],
      ),
    );
  }
}

class _ChartBody extends StatelessWidget {
  const _ChartBody({required this.kind, required this.days});

  final ReadingKind kind;
  final List<ReadingDay> days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final withReadings = days.where((ReadingDay d) => d.high != null).length;
    if (withReadings == 0) {
      return SizedBox(
        key: const Key('chart-empty'),
        height: 160,
        child: Center(
          child: Text(
            l10n.chartEmpty,
            style: TextStyle(fontSize: 15, color: colors.fg2),
          ),
        ),
      );
    }
    final bp = kind == ReadingKind.bloodPressure;
    final summary = l10n.chartSummary(
      formatWhole(context, withReadings),
      formatWhole(context, days.length),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(summary, style: TextStyle(fontSize: 15, color: colors.fg2)),
        const SizedBox(height: 10),
        Semantics(
          key: const Key('readings-chart-paint'),
          container: true,
          label: summary,
          child: SizedBox(
            height: 240,
            child: CustomPaint(
              painter: ReadingsChartPainter(
                days: days,
                direction: Directionality.of(context),
                bandLow: bp ? bpStage1Diastolic : glucoseFastingMin,
                bandHigh: bp ? bpElevatedSystolic : glucoseFastingMax,
                floor: 40,
                ceiling: bp ? 200 : 300,
                high: bp ? colors.protein : colors.carb,
                low: colors.signal,
                band: colors.ok.withValues(alpha: 0.14),
                bar: colors.fg3.withValues(alpha: 0.35),
                line: colors.line,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              formatMonthDay(context, days.first.date),
              style: TextStyle(fontSize: 13, color: colors.fg3),
            ),
            Text(
              formatMonthDay(context, days.last.date),
              style: TextStyle(fontSize: 13, color: colors.fg3),
            ),
          ],
        ),
      ],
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
          width: 14,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

/// Lines of the daily mean reading (two for blood pressure) above a shaded
/// target band, with a strip of daily intake bars at the bottom.
class ReadingsChartPainter extends CustomPainter {
  ReadingsChartPainter({
    required this.days,
    required this.direction,
    required this.bandLow,
    required this.bandHigh,
    required this.floor,
    required this.ceiling,
    required this.high,
    required this.low,
    required this.band,
    required this.bar,
    required this.line,
  });

  final List<ReadingDay> days;
  final TextDirection direction;
  final int bandLow;
  final int bandHigh;
  final double floor;
  final double ceiling;
  final Color high;
  final Color low;
  final Color band;
  final Color bar;
  final Color line;

  static const stripShare = 0.24;

  @override
  void paint(Canvas canvas, Size size) {
    final count = days.length;
    if (count == 0) {
      return;
    }
    final stripHeight = size.height * stripShare;
    final plotHeight = size.height - stripHeight - 8;
    var top = ceiling;
    var bottom = floor;
    for (final day in days) {
      for (final value in <double?>[day.high, day.low]) {
        if (value != null) {
          top = math.max(top, value + 10);
          bottom = math.min(bottom, value - 10);
        }
      }
    }
    final span = math.max(top - bottom, 1);
    double y(num value) => plotHeight * (1 - (value - bottom) / span);
    final slot = size.width / count;
    final rtl = direction == TextDirection.rtl;
    double x(int index) => ((rtl ? count - 1 - index : index) + 0.5) * slot;

    canvas.drawRect(
      Rect.fromLTRB(0, y(bandHigh), size.width, y(bandLow)),
      Paint()..color = band,
    );
    canvas.drawLine(
      Offset(0, plotHeight),
      Offset(size.width, plotHeight),
      Paint()..color = line,
    );

    _series(canvas, (ReadingDay d) => d.high, high, x, y);
    _series(canvas, (ReadingDay d) => d.low, low, x, y);

    final maxIntake = days.fold<double>(
      0,
      (double most, ReadingDay day) => math.max(most, day.intake ?? 0),
    );
    if (maxIntake <= 0) {
      return;
    }
    final stripTop = size.height - stripHeight;
    for (var index = 0; index < count; index++) {
      final intake = days[index].intake;
      if (intake == null || intake <= 0) {
        continue;
      }
      final height = stripHeight * (intake / maxIntake);
      final width = math.min(slot * 0.56, 18.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x(index) - width / 2,
            stripTop + stripHeight - height,
            width,
            height,
          ),
          const Radius.circular(4),
        ),
        Paint()..color = bar,
      );
    }
  }

  void _series(
    Canvas canvas,
    double? Function(ReadingDay day) pick,
    Color color,
    double Function(int index) x,
    double Function(num value) y,
  ) {
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = color;
    Offset? previous;
    for (var index = 0; index < days.length; index++) {
      final value = pick(days[index]);
      if (value == null) {
        continue;
      }
      final point = Offset(x(index), y(value));
      if (previous != null) {
        canvas.drawLine(previous, point, stroke);
      }
      canvas.drawCircle(point, 3.5, dot);
      previous = point;
    }
  }

  @override
  bool shouldRepaint(ReadingsChartPainter oldDelegate) => true;
}

/// «آخر قراءة» on Today.
class LatestReadingCard extends ConsumerWidget {
  const LatestReadingCard({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final latest = ref.watch(latestReadingProvider).asData?.value;
    final tone = latest == null
        ? colors.brand
        : toneColor(colors, latest.category.tone);
    return AppCard(
      key: const Key('latest-reading-card'),
      tint: tone,
      onTap: onOpen,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          EmojiTile(
            latest?.kind == ReadingKind.glucose ? 'drop-of-blood' : 'red-heart',
            size: 48,
            tint: tone,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.healthLatestTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (latest == null)
                  Text(
                    l10n.healthLatestEmpty,
                    style: TextStyle(fontSize: 15, color: colors.fg2),
                  )
                else ...<Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        latest.value,
                        textDirection: TextDirection.ltr,
                        style: colors.numeric.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colors.fg,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(child: CategoryPill(category: latest.category)),
                    ],
                  ),
                  Text(
                    formatReadingTime(context, latest.measuredAt),
                    style: TextStyle(fontSize: 13, color: colors.fg3),
                  ),
                  if (latest.deviceName != null)
                    Text(
                      latest.deviceName!,
                      key: const Key('latest-reading-source'),
                      style: TextStyle(fontSize: 13, color: colors.fg3),
                    ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 22),
        ],
      ),
    );
  }
}
