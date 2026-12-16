import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/kit.dart';
import '../../logging/data/logging_providers.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/data/plan_sync.dart';
import '../../plan/domain/plan_dates.dart';
import '../data/custom_nutrition_api.dart';
import '../domain/plan_draft.dart';
import 'custom_nutrition_sheet.dart';

class CustomDayPanel extends ConsumerStatefulWidget {
  const CustomDayPanel({required this.day, super.key});
  final Json day;

  @override
  ConsumerState<CustomDayPanel> createState() => _CustomDayPanelState();
}

class _CustomDayPanelState extends ConsumerState<CustomDayPanel> {
  final _corrections = <int, ({String uuid, double servings})>{};
  bool busy = false;
  String? error;
  String get date => widget.day['date'] as String;

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
      if (!mounted) return;
      ref.invalidate(customDayProvider);
      // The write has succeeded; refresh failure must not retry the write.
      try {
        await ref.read(syncTriggerProvider).now();
        await ref.read(planSyncProvider).refresh();
      } on Object {
        // Next sync will refresh the local ledger.
      }
    } on Object {
      if (mounted) {
        setState(
          () =>
              error = AppLocalizations.of(context)
                  .customNutritionCouldNotCompleteTheAction,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> confirm(String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context).customNutritionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppLocalizations.of(context).customNutritionConfirm),
            ),
          ],
        ),
      ) ??
      false;

  Future<double?> portion(double previous) async {
    final controller = TextEditingController(text: previous.toString());
    try {
      return await showDialog<double>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) {
            final value = planNumber(controller.text);
            return AlertDialog(
              title: Text(AppLocalizations.of(context).customNutritionServings),
              content: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setDialogState(() {}),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    AppLocalizations.of(context).customNutritionCancel,
                  ),
                ),
                FilledButton(
                  onPressed:
                      value != null &&
                          value.isFinite &&
                          value >= 0.001 &&
                          value <= 10
                      ? () => Navigator.pop(context, value)
                      : null,
                  child: Text(
                    AppLocalizations.of(context).customNutritionConfirm,
                  ),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    final items = (day['items'] as List).map(jsonObject);
    final totals = jsonObject(day['totals']);
    final now = ref.watch(planClockProvider)();
    final today = isoDate(dateOnly(now));
    final editable = date.compareTo(today) >= 0;
    final loggable = date == today;
    final api = ref.read(customNutritionApiProvider);
    final pending =
        ref.watch(customPendingProvider).asData?.value ?? const <int, String>{};
    return AppCard(
      key: const Key('custom-day-panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            day['name'] as String,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            day['source'] == 'NUTRITIONIST'
                ? AppLocalizations.of(context)
                      .customNutritionDietitianPlanUserEntered
                : AppLocalizations.of(context).customNutritionPersonalPlan,
          ),
          Text(
            "${day['completed']} / ${day['total']} ${AppLocalizations.of(context).customNutritionMealsLogged}",
          ),
          Text(
            "${AppLocalizations.of(context).customNutritionPlannedEnergy}: ${totals['kcal'] ?? AppLocalizations.of(context).customNutritionIncomplete}",
          ),
          if (day['target_kcal'] != null)
            Text(
              "${AppLocalizations.of(context).customNutritionSeparatePlanTarget}: ${day['target_kcal']} kcal",
            ),
          for (final item in items) ...[
            const Divider(),
            Text(
              jsonObject(item['meal'])['name'] as String,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              [
                slotText(context, item['slot'] as String),
                if (item['clock_time'] != null) item['clock_time'],
                "${item['servings']} ${AppLocalizations.of(context).customNutritionServings2}",
                "${jsonObject(item['nutrients'])['kcal'] ?? '—'} kcal",
              ].join(' · '),
            ),
            Wrap(
              spacing: 8,
              children: [
                if (pending.containsKey(item['id'])) ...[
                  Text(
                    AppLocalizations.of(context)
                        .customNutritionAwaitingSyncOrReview,
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => run(() async {
                            await ref
                                .read(loggingRepositoryProvider)
                                .undoLog(pending[item['id']]!);
                          }),
                    child: Text(
                      AppLocalizations.of(context).customNutritionUndo,
                    ),
                  ),
                ] else if (item['log_id'] == null && loggable)
                  FilledButton(
                    onPressed: busy
                        ? null
                        : () => run(() async {
                            await ref
                                .read(loggingRepositoryProvider)
                                .logCustomPlannedMeal(
                                  itemId: item['id'] as int,
                                  name:
                                      jsonObject(item['meal'])['name']
                                          as String,
                                  date: date,
                                  slot: item['slot'] as String,
                                  servings: (item['servings'] as num)
                                      .toDouble(),
                                  totals: jsonObject(item['nutrients']),
                                );
                          }),
                    child: Text(
                      AppLocalizations.of(context).customNutritionIAteIt,
                    ),
                  ),
                if (item['log_id'] == null &&
                    editable &&
                    !pending.containsKey(item['id']))
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () async {
                            await openCustomNutrition(
                              context,
                              date: date,
                              addToDay: true,
                              replaceId: item['id'] as int,
                              initialItem: item,
                            );
                          },
                    child: Text(
                      AppLocalizations.of(context).customNutritionEditReplace,
                    ),
                  ),
                if (item['log_id'] != null) ...[
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => run(() async {
                            final id = item['log_id'] as int;
                            final pending = _corrections[id];
                            final amount =
                                pending?.servings ??
                                await portion(
                                  (item['consumed_servings'] as num? ??
                                          item['servings'] as num)
                                      .toDouble(),
                                );
                            if (amount == null || !mounted) return;
                            final request = _corrections.putIfAbsent(
                              id,
                              () =>
                                  (uuid: customOperationId(), servings: amount),
                            );
                            await api.correct(
                              id,
                              request.servings,
                              request.uuid,
                            );
                            _corrections.remove(id);
                          }),
                    child: Text(
                      AppLocalizations.of(context)
                          .customNutritionCorrectPortion,
                    ),
                  ),
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => run(() async {
                            if (await confirm(
                              AppLocalizations.of(context)
                                  .customNutritionUndoThisMealLog,
                            )) {
                              await api.undo(item['log_id'] as int);
                            }
                          }),
                    child: Text(
                      AppLocalizations.of(context).customNutritionUndo,
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (editable) ...[
            const Divider(),
            if (day['source'] == 'NUTRITIONIST')
              Text(
                AppLocalizations.of(context)
                    .customNutritionYourEditsAreNotDietitian,
              ),
            OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () => openCustomNutrition(
                      context,
                      date: date,
                      addToDay: true,
                    ),
              icon: const Icon(Icons.add),
              label: Text(
                AppLocalizations.of(context).customNutritionAddPlannedMeal,
              ),
            ),
            TextButton(
              onPressed: busy
                  ? null
                  : () => run(() async {
                      if (await confirm(
                        AppLocalizations.of(context)
                            .customNutritionReturnToSystemPlansFrom,
                      )) {
                        await api.returnToSystem(date);
                      }
                    }),
              child: Text(
                AppLocalizations.of(context).customNutritionReturnToSystemPlan,
              ),
            ),
          ],
          if (busy) const LinearProgressIndicator(),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }
}
