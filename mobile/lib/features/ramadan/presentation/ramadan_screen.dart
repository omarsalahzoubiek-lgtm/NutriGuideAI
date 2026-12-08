import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/kit.dart';
import '../../plan/data/user_context.dart';
import '../../plan/presentation/plan_format.dart';
import '../data/ramadan_controller.dart';

/// «وضع رمضان»: the switch is saved on the server (only new plans change);
/// suhoor and iftar times stay on the phone.
class RamadanScreen extends ConsumerStatefulWidget {
  const RamadanScreen({super.key});

  @override
  ConsumerState<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends ConsumerState<RamadanScreen> {
  var _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(ramadanProvider.notifier).refresh());
  }

  Future<void> _toggle(bool on) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(ramadanProvider.notifier).setEnabled(enabled: on);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.ramadanSaveFailed)));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _pick({required bool suhoor, required int current}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) {
      return;
    }
    final minutes = picked.hour * 60 + picked.minute;
    await ref
        .read(ramadanProvider.notifier)
        .setTimes(
          suhoorMinutes: suhoor ? minutes : null,
          iftarMinutes: suhoor ? null : minutes,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final theme = Theme.of(context);
    final settings = ref.watch(ramadanProvider);
    final conditions = ref.watch(userContextProvider)?.conditions ?? const [];
    final diabetes = conditions.any((code) => code.startsWith('DIABETES'));
    String clock(int minutes) => formatHm(
      context,
      '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}',
    );
    Widget note(String text, {Color? color, String key = ''}) => Container(
      key: key.isEmpty ? null : Key(key),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color ?? colors.surface,
        borderRadius: BorderRadius.circular(cardRadius),
        border: Border.all(color: colors.line),
      ),
      child: Text(text),
    );
    return AppScaffold(
      key: const Key('ramadan-screen'),
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        foregroundColor: colors.fg,
        title: Text(l10n.ramadanTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(l10n.ramadanIntro),
            const SizedBox(height: 12),
            SwitchListTile(
              key: const Key('ramadan-switch'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.ramadanSwitch),
              subtitle: Text(
                l10n.ramadanExistingPlans,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.fg2),
              ),
              value: settings.enabled,
              onChanged: _busy ? null : (on) => unawaited(_toggle(on)),
            ),
            const Divider(),
            ListTile(
              key: const Key('ramadan-suhoor'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.nights_stay_rounded),
              title: Text(l10n.ramadanSuhoorTime),
              trailing: Text(clock(settings.suhoorMinutes)),
              onTap: () => unawaited(
                _pick(suhoor: true, current: settings.suhoorMinutes),
              ),
            ),
            ListTile(
              key: const Key('ramadan-iftar'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.wb_twilight_rounded),
              title: Text(l10n.ramadanIftarTime),
              trailing: Text(clock(settings.iftarMinutes)),
              onTap: () => unawaited(
                _pick(suhoor: false, current: settings.iftarMinutes),
              ),
            ),
            Text(
              l10n.ramadanTimesNote,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.fg2),
            ),
            const SizedBox(height: 16),
            if (diabetes) ...<Widget>[
              note(
                l10n.ramadanDiabetesWarning,
                color: colors.warn.withValues(alpha: 0.14),
                key: 'ramadan-diabetes',
              ),
              const SizedBox(height: 10),
            ],
            note(l10n.ramadanGeneralNote),
            const SizedBox(height: 10),
            Text(
              l10n.ramadanSource,
              style: theme.textTheme.labelSmall?.copyWith(color: colors.fg2),
            ),
          ],
        ),
      ),
    );
  }
}
