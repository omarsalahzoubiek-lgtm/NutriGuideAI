import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/emoji.dart';
import '../../../core/ui/motion.dart';
import '../../plan/presentation/plan_format.dart';
import '../data/water_providers.dart';
import '../domain/water.dart';

/// Records the selected amount through the existing local log and outbox.
/// A failed write leaves its picker open so the user can retry.
Future<bool> saveWaterAmount(
  BuildContext context,
  WidgetRef ref,
  int amount,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final repository = ref.read(waterRepositoryProvider);
  void feedback(String message) {
    if (messenger == null || !messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  try {
    await repository.add(amount);
    unawaited(HapticFeedback.lightImpact());
    feedback(l10n.waterSaved);
    return true;
  } on WaterException catch (error) {
    feedback(
      error.code == 'VALIDATION_ERROR'
          ? l10n.waterRangeError
          : l10n.failureGeneric,
    );
  } on Object {
    feedback(l10n.failureGeneric);
  }
  return false;
}

/// Compatibility entry point for existing water actions.
Future<void> addWater(BuildContext context, WidgetRef ref, int amount) async {
  await saveWaterAmount(context, ref, amount);
}

/// Accessible tap alternative to the press, slide and release gesture.
Future<void> showWaterAmountSheet(BuildContext context) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) => const _AmountSheet(),
  );
}

class _AmountSheet extends StatelessWidget {
  const _AmountSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('water-amount-sheet'),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.waterChooseAmount,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.waterQuickHint,
              style: TextStyle(color: context.appColors.fg2),
            ),
            const SizedBox(height: 16),
            const WaterAmountChoices(closeOnSave: true),
          ],
        ),
      ),
    );
  }
}

/// Four explicit amounts and a separate custom action; never a hidden
/// default amount. A single in-flight write disables every option.
class WaterAmountChoices extends ConsumerStatefulWidget {
  const WaterAmountChoices({this.closeOnSave = false, super.key});

  final bool closeOnSave;

  @override
  ConsumerState<WaterAmountChoices> createState() => _WaterAmountChoicesState();
}

class _WaterAmountChoicesState extends ConsumerState<WaterAmountChoices> {
  var _busy = false;

  Future<void> _save(int amount) async {
    if (_busy) return;
    setState(() => _busy = true);
    final saved = await saveWaterAmount(context, ref, amount);
    if (!mounted) return;
    if (saved && widget.closeOnSave) {
      Navigator.of(context).pop();
    } else {
      setState(() => _busy = false);
    }
  }

  Future<void> _custom() async {
    if (_busy) return;
    setState(() => _busy = true);
    final saved = await _showCustomAmount(context);
    if (!mounted) return;
    if (saved == true && widget.closeOnSave) {
      Navigator.of(context).pop();
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final labels = <int, (String, String)>{
      100: (l10n.waterQuickSmall, 'teacup-without-handle'),
      250: (l10n.waterQuickCup, 'tumbler-glass'),
      330: (l10n.waterQuickStandard, 'potable-water'),
      500: (l10n.waterQuickBottle, 'potable-water'),
    };
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final columns = constraints.maxWidth >= 520 ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                for (final amount in waterQuickAmounts)
                  SizedBox(
                    width: width,
                    child: FilledButton.tonal(
                      key: Key('water-add-$amount'),
                      onPressed: _busy ? null : () => unawaited(_save(amount)),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 14,
                        ),
                        minimumSize: const Size(48, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Emoji(labels[amount]!.$2, size: 26),
                          const SizedBox(height: 6),
                          Text(
                            l10n.waterAmountMl(formatWhole(context, amount)),
                            textAlign: TextAlign.center,
                            style: colors.numeric.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            labels[amount]!.$1,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('water-custom'),
              onPressed: _busy ? null : () => unawaited(_custom()),
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.tune_rounded, size: 20),
              label: Text(l10n.waterCustomTitle),
            ),
          ],
        );
      },
    );
  }
}

Future<bool?> _showCustomAmount(BuildContext context) {
  return showAppSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) => const _CustomSheet(),
  );
}

/// A custom glass is 50–1000 ml in steps of 50. The 330 ml bottle remains
/// available as a quick amount, separately from this stepped control.
Future<void> showWaterCustomSheet(BuildContext context) async {
  await _showCustomAmount(context);
}

class _CustomSheet extends ConsumerStatefulWidget {
  const _CustomSheet();

  @override
  ConsumerState<_CustomSheet> createState() => _CustomSheetState();
}

class _CustomSheetState extends ConsumerState<_CustomSheet> {
  var _amount = 300;
  var _busy = false;

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final saved = await saveWaterAmount(context, ref, _amount);
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('water-custom-sheet'),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.waterCustomTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                IconButton.filledTonal(
                  key: const Key('water-custom-minus'),
                  tooltip: l10n.waterDecreaseAmount,
                  onPressed: _busy || _amount <= waterMinMl
                      ? null
                      : () => setState(() => _amount -= waterStepMl),
                  icon: const Icon(Icons.remove_rounded),
                ),
                Expanded(
                  child: Text(
                    l10n.waterAmountMl(formatWhole(context, _amount)),
                    key: const Key('water-custom-value'),
                    textAlign: TextAlign.center,
                    style: colors.numeric.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: colors.fg,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  key: const Key('water-custom-plus'),
                  tooltip: l10n.waterIncreaseAmount,
                  onPressed: _busy || _amount >= waterMaxMl
                      ? null
                      : () => setState(() => _amount += waterStepMl),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            Slider(
              key: const Key('water-custom-slider'),
              min: waterMinMl.toDouble(),
              max: waterMaxMl.toDouble(),
              divisions: (waterMaxMl - waterMinMl) ~/ waterStepMl,
              value: _amount.toDouble(),
              label: l10n.waterAmountMl(formatWhole(context, _amount)),
              onChanged: _busy
                  ? null
                  : (double value) {
                      setState(() {
                        _amount =
                            waterMinMl +
                            ((value - waterMinMl) / waterStepMl).round() *
                                waterStepMl;
                      });
                    },
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: <Widget>[
                for (final chip in waterChips)
                  ChoiceChip(
                    key: Key('water-chip-$chip'),
                    label: Text(l10n.waterAmountMl(formatWhole(context, chip))),
                    selected: _amount == chip,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _amount = chip),
                  ),
              ],
            ),
            if (_amount > waterLargeMl)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  l10n.waterLargeTip,
                  key: const Key('water-large-tip'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.fg2),
                ),
              ),
            const SizedBox(height: 18),
            FilledButton(
              key: const Key('water-custom-add'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _busy ? null : () => unawaited(_save()),
              child: Text(l10n.waterAdd),
            ),
          ],
        ),
      ),
    );
  }
}
