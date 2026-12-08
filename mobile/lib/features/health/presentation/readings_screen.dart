import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/emoji.dart';
import '../../../core/ui/kit.dart';
import '../../../core/ui/rise_in.dart';
import '../../../core/ui/skeleton.dart';
import '../../../core/ui/swipe_delete.dart';
import '../../logging/data/logging_providers.dart';
import '../../plan/presentation/plan_format.dart';
import '../data/health_providers.dart';
import '../domain/reading.dart';
import 'reading_labels.dart';
import 'reading_sheet.dart';

/// «قراءاتي»: blood pressure or glucose readings, newest first.
class ReadingsScreen extends ConsumerStatefulWidget {
  const ReadingsScreen({
    this.initialKind = ReadingKind.bloodPressure,
    super.key,
  });

  final ReadingKind initialKind;

  @override
  ConsumerState<ReadingsScreen> createState() => _ReadingsScreenState();
}

class _ReadingsScreenState extends ConsumerState<ReadingsScreen> {
  /// Readings swiped away whose undo bar is still showing.
  final _hidden = <String>{};

  void _delete(HealthReading reading) {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(healthRepositoryProvider);
    final id = reading.clientUuid;
    setState(() => _hidden.add(id));
    deleteWithUndo(
      messenger: ScaffoldMessenger.of(context),
      message: l10n.readingDeleted,
      undoLabel: l10n.undoAction,
      onUndo: () {
        if (mounted) setState(() => _hidden.remove(id));
      },
      onCommit: () async {
        await repository.delete(id);
        if (mounted) setState(() => _hidden.remove(id));
      },
    );
  }

  late ReadingKind _kind = widget.initialKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final readings = ref.watch(readingsProvider(_kind));
    return AppScaffold(
      key: const Key('readings-screen'),
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(l10n.healthTitle),
        backgroundColor: colors.bg,
        actions: <Widget>[
          IconButton(
            key: const Key('readings-devices'),
            tooltip: l10n.devicesTitle,
            icon: const Icon(Icons.watch_rounded),
            onPressed: () => context.push('/devices'),
          ),
          IconButton(
            key: const Key('readings-chart'),
            tooltip: l10n.healthChartOpen,
            icon: const Icon(Icons.show_chart_rounded),
            onPressed: () => context.push('/health/chart?kind=${_kind.wire}'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('readings-add'),
        backgroundColor: colors.brand,
        foregroundColor: colors.onBrand,
        onPressed: () => unawaited(showReadingSheet(context, kind: _kind)),
        icon: const Icon(Icons.add),
        label: Text(l10n.healthAdd),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(syncTriggerProvider).now();
          ref.invalidate(readingInsightsProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 18, 96),
          children: <Widget>[
            Center(
              child: SegToggle<ReadingKind>(
                key: const Key('readings-kind'),
                options: <(ReadingKind, String)>[
                  (ReadingKind.bloodPressure, l10n.healthBp),
                  (ReadingKind.glucose, l10n.healthGlucose),
                ],
                value: _kind,
                onChanged: (ReadingKind kind) => setState(() => _kind = kind),
              ),
            ),
            const SizedBox(height: 14),
            InsightsCard(kind: _kind),
            const SizedBox(height: 14),
            ...switch (readings) {
              AsyncData(:final value) when value.isEmpty => <Widget>[
                _EmptyReadings(kind: _kind),
              ],
              AsyncData(:final value) => staggered(<Widget>[
                for (final reading in value)
                  if (!_hidden.contains(reading.clientUuid))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SwipeToDelete(
                        itemKey: reading.clientUuid,
                        label: l10n.swipeDelete,
                        onDismissed: () => _delete(reading),
                        child: ReadingTile(reading: reading),
                      ),
                    ),
              ]),
              AsyncError() => <Widget>[
                Center(child: Text(l10n.failureGeneric)),
              ],
              _ => <Widget>[const SkeletonList()],
            },
          ],
        ),
      ),
    );
  }
}

class ReadingTile extends StatelessWidget {
  const ReadingTile({required this.reading, super.key});

  final HealthReading reading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final tone = toneColor(colors, reading.category.tone);
    final context0 = reading.glucoseContext;
    final detail = <String>[
      if (reading.pulse != null)
        l10n.healthPulseValue(formatWhole(context, reading.pulse!)),
      if (context0 != null) contextLabel(l10n, context0),
      if (reading.pending) l10n.healthPending,
      if (reading.rejected) l10n.healthRejected,
      if (reading.deviceName != null) reading.deviceName!,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppCard(
          key: Key('reading-${reading.clientUuid}'),
          tint: tone,
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
          onTap: () => unawaited(showReadingSheet(context, initial: reading)),
          child: Row(
            children: <Widget>[
              EmojiTile(
                reading.kind == ReadingKind.bloodPressure
                    ? 'red-heart'
                    : 'drop-of-blood',
                size: 46,
                tint: tone,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              reading.value,
                              textDirection: TextDirection.ltr,
                              style: colors.numeric.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: colors.fg,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              readingUnit(l10n, reading.kind),
                              style: TextStyle(fontSize: 13, color: colors.fg3),
                            ),
                          ],
                        ),
                        CategoryPill(category: reading.category),
                      ],
                    ),
                    Text(
                      formatReadingTime(context, reading.measuredAt),
                      style: TextStyle(fontSize: 15, color: colors.fg2),
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail.join(' · '),
                        style: TextStyle(
                          fontSize: 13,
                          color: reading.rejected ? colors.danger : colors.fg3,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (reading.urgent) ...<Widget>[
          const SizedBox(height: 6),
          const UrgentBanner(),
        ],
      ],
    );
  }
}

class _EmptyReadings extends StatelessWidget {
  const _EmptyReadings({required this.kind});

  final ReadingKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return AppCard(
      key: const Key('readings-empty'),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: <Widget>[
          Emoji(
            kind == ReadingKind.bloodPressure ? 'red-heart' : 'drop-of-blood',
            size: 56,
          ),
          const SizedBox(height: 12),
          Text(
            kind == ReadingKind.bloodPressure
                ? l10n.healthEmptyBp
                : l10n.healthEmptyGlucose,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.healthEmptyBody,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: colors.fg2),
          ),
        ],
      ),
    );
  }
}

/// The server's observation for [kind], with its counts; never a diagnosis.
class InsightsCard extends ConsumerWidget {
  const InsightsCard({required this.kind, super.key});

  final ReadingKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final insights = ref.watch(readingInsightsProvider);
    final List<String> lines;
    var footnote = true;
    switch (insights) {
      case AsyncData(:final value):
        lines = _lines(context, l10n, value);
        footnote = lines.isNotEmpty;
      case AsyncError():
        lines = const <String>[];
        footnote = false;
      default:
        return const AppCard(
          key: Key('insights-loading'),
          child: SizedBox(
            height: 48,
            child: Center(child: LinearProgressIndicator()),
          ),
        );
    }
    final body = insights.hasError
        ? <String>[l10n.insightsOffline]
        : lines.isEmpty
        ? <String>[l10n.insightsMore]
        : lines;
    return AppCard(
      key: const Key('insights-card'),
      tint: colors.signal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          EmojiTile('light-bulb', size: 46, tint: colors.signal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.insightsTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                for (final line in body)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      line,
                      style: TextStyle(fontSize: 15, color: colors.fg),
                    ),
                  ),
                if (footnote)
                  Text(
                    l10n.insightsDisclaimer,
                    style: TextStyle(fontSize: 13, color: colors.fg3),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _lines(
    BuildContext context,
    AppLocalizations l10n,
    ReadingInsights insights,
  ) {
    if (kind == ReadingKind.bloodPressure) {
      final pressure = insights.bloodPressure;
      if (pressure == null) {
        return const <String>[];
      }
      return <String>[
        l10n.insightsBp(
          formatSaltGrams(context, pressure.sodiumLimitMg),
          formatFixed(context, pressure.overMean, 1),
          formatWhole(context, pressure.overN),
          formatFixed(context, pressure.withinMean, 1),
          formatWhole(context, pressure.withinN),
        ),
      ];
    }
    final bands = insights.glucose;
    if (bands == null) {
      return const <String>[];
    }
    return <String>[
      for (final band in bands)
        l10n.insightsGlucose(
          formatWhole(context, band.carbMaxG),
          formatWhole(context, band.meanGlucose),
          formatWhole(context, band.carbMinG),
          formatWhole(context, band.n),
        ),
    ];
  }
}
