import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/kit.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/presentation/plan_format.dart';
import '../data/report_source.dart';
import '../domain/report.dart';
import 'report_pdf.dart';

/// «تقرير لأخصائي التغذية»: pick a period, see what it holds, then create
/// the PDF on the phone and hand it to the system share sheet.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  var _days = 30;
  var _busy = false;

  Future<void> _share(ReportInputs inputs) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final (regular, bold) = await ref.read(reportFontsProvider.future);
      final now = ref.read(planClockProvider)();
      final bytes = await buildReportPdf(
        report: assembleReport(inputs),
        l10n: l10n,
        regular: regular,
        bold: bold,
        createdAt: now,
      );
      final day =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';
      await ref.read(reportShareProvider)(bytes, 'nutriguide-report-$day.pdf');
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportFailed)));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final inputs = ref.watch(reportInputsProvider(_days));
    final ready = inputs.asData?.value;
    final report = ready == null ? null : assembleReport(ready);
    return AppScaffold(
      key: const Key('report-screen'),
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.reportTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(l10n.reportIntro),
            const SizedBox(height: 16),
            SegmentedButton<int>(
              key: const Key('report-period'),
              showSelectedIcon: false,
              segments: <ButtonSegment<int>>[
                for (final days in const <int>[30, 90])
                  ButtonSegment<int>(
                    value: days,
                    label: Text(l10n.reportDays(formatWhole(context, days))),
                  ),
              ],
              selected: <int>{_days},
              onSelectionChanged: (Set<int> value) {
                setState(() => _days = value.first);
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(cardRadius),
                border: Border.all(color: colors.line),
              ),
              child: report == null
                  ? const Center(child: CircularProgressIndicator())
                  : Text(
                      l10n.reportPreview(
                        formatWhole(context, report.loggedDays),
                        formatWhole(
                          context,
                          report.bpCount + report.glucoseCount,
                        ),
                        formatWhole(context, report.weights.length),
                      ),
                      key: const Key('report-preview'),
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.lock_outline_rounded, size: 18, color: colors.fg2),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.reportPrivacy,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.fg2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('report-share'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
              onPressed: ready == null || _busy
                  ? null
                  : () => unawaited(_share(ready)),
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_rounded),
              label: Text(_busy ? l10n.reportBuilding : l10n.reportShare),
            ),
          ],
        ),
      ),
    );
  }
}
