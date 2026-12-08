import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/emoji.dart';
import '../../../core/ui/kit.dart';
import '../../../core/ui/rise_in.dart';
import '../../../core/ui/skeleton.dart';
import '../../catalog/presentation/format_amount.dart';
import '../data/products_providers.dart';
import 'product_sheet.dart';

/// The last 20 scans, kept on the phone only.
class ScanHistoryScreen extends ConsumerWidget {
  const ScanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final history = ref.watch(scanHistoryProvider);
    return AppScaffold(
      key: const Key('scan-history'),
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.scanHistory), backgroundColor: colors.bg),
      body: switch (history) {
        AsyncData(:final value) when value.isEmpty => Center(
          key: const Key('scan-history-empty'),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Emoji('shopping-cart', size: 64),
                const SizedBox(height: 12),
                Text(
                  l10n.scanHistoryEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: colors.fg2),
                ),
              ],
            ),
          ),
        ),
        AsyncData(:final value) => ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 18, 24),
          children: staggered(<Widget>[
            for (final entry in value)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  key: Key('scan-${entry.barcode}'),
                  padding: const EdgeInsets.all(12),
                  onTap: () => unawaited(
                    showProductSheet(context, barcode: entry.barcode),
                  ),
                  child: Row(
                    children: <Widget>[
                      GradeBadge(grade: entry.grade, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              entry.name ?? entry.barcode,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              <String>[
                                ?entry.brand,
                                formatUpdated(context, entry.scannedAt),
                              ].join(' · '),
                              style: TextStyle(fontSize: 13, color: colors.fg3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ]),
        ),
        AsyncError() => Center(child: Text(l10n.failureGeneric)),
        _ => const SingleChildScrollView(
          child: SkeletonList(padding: EdgeInsets.all(16)),
        ),
      },
    );
  }
}
