import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/kit.dart';
import '../../../core/ui/motion.dart';
import '../../logging/data/logging_providers.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/data/plan_sync.dart';
import '../../plan/domain/plan_dates.dart';
import '../data/custom_nutrition_api.dart';
import '../domain/plan_draft.dart';

part 'plan_editor.dart';

Future<void> openCustomNutrition(
  BuildContext context, {
  required String date,
  bool plan = false,
  int? replaceId,
  Json? initialItem,
  bool addToDay = false,
}) async {
  await Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => plan
          ? _PlanEditor(date: date)
          : _Editor(
              date: date,
              replaceId: replaceId,
              initialItem: initialItem,
              addToDay: addToDay,
            ),
    ),
  );
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({
    required this.date,
    this.addToDay = false,
    this.inPlan = false,
    this.initialItem,
    this.replaceId,
  });
  final String date;
  final bool inPlan;
  final bool addToDay;
  final Json? initialItem;
  final int? replaceId;
  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final form = GlobalKey<FormState>();
  final details = ExpansibleController();
  bool get scheduled => widget.addToDay || widget.inPlan;
  AppLocalizations get l => AppLocalizations.of(context);
  final name = TextEditingController();

  final kcal = TextEditingController();
  final protein = TextEditingController();
  final carb = TextEditingController();
  final fat = TextEditingController();
  final fiber = TextEditingController();
  final sodium = TextEditingController();
  final sugars = TextEditingController();
  final saturated = TextEditingController();
  final ingredient = TextEditingController();
  final grams = TextEditingController();
  final ingredients = <Json>[];
  bool ingredientMode = false;
  Json? preview;
  final servings = TextEditingController(text: '1');

  String? slot;

  var busy = false;
  var save = false;
  var log = true;
  String? time;
  String? error;
  int? savedMealId;
  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    if (item != null) {
      slot = item['slot'] as String?;
      time = item['clock_time'] as String?;
      servings.text = displayAmount(item['servings']);
      _fillMeal(jsonObject(item['meal']));
    }
  }

  @override
  void dispose() {
    for (final controller in [
      name,
      kcal,
      protein,
      carb,
      fat,
      fiber,
      sodium,
      sugars,
      saturated,
      ingredient,
      grams,
      servings,
    ]) {
      controller.dispose();
    }
    details.dispose();
    super.dispose();
  }

  double? _number(TextEditingController c) {
    if (c.text.trim().isEmpty) return null;
    final value = planNumber(c.text);
    if (value == null || !value.isFinite) {
      throw const FormatException('number');
    }
    return value;
  }

  double _portion() {
    final value = _number(servings);
    if (value == null || value < 0.001 || value > 10) {
      throw const FormatException('servings');
    }
    return value;
  }

  Json _meal() {
    if (ingredientMode) {
      final label = privateMeal(name.text)['name'];
      if (ingredient.text.trim().isNotEmpty || grams.text.trim().isNotEmpty) {
        throw const FormatException('pending_ingredient');
      }
      if (ingredients.isEmpty || ingredients.length > 20) {
        throw const FormatException('ingredients');
      }
      return {
        'name': label,
        'mode': 'INGREDIENTS',
        'items': List<Json>.of(ingredients),
      };
    }
    return privateMeal(
      name.text,
      nutrients: {
        'kcal': ?_number(kcal),
        'protein_g': ?_number(protein),
        'carb_g': ?_number(carb),
        'fat_g': ?_number(fat),
        'fiber_g': ?_number(fiber),
        'sodium_mg': ?_number(sodium),
        'sugars_g': ?_number(sugars),
        'saturated_fat_g': ?_number(saturated),
      },
    );
  }

  Future<void> _addIngredient({required bool catalog}) => _run(() async {
    final label = ingredient.text.trim();
    final amount = _number(grams);
    if (label.isEmpty ||
        label.length > (catalog ? 60 : 120) ||
        amount == null ||
        amount <= 0 ||
        amount > 3000 ||
        ingredients.length >= 20) {
      throw const FormatException('ingredient');
    }
    Json? choice;
    if (catalog) {
      final results = await ref
          .read(customNutritionApiProvider)
          .ingredients(label);
      if (!mounted) return;
      choice = await showDialog<Json>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(
            AppLocalizations.of(context)
                .customNutritionChooseMatchingIngredient,
          ),
          children: [
            if (results.isEmpty)
              Text(AppLocalizations.of(context).customNutritionNoResults),
            for (final item in results)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, item),
                child: Text(item['name'] as String),
              ),
          ],
        ),
      );
      if (choice == null || !mounted) return;
    }
    setState(() {
      ingredients.add({
        'label': choice?['name'] ?? label,
        'grams': amount,
        'ingredient_id': choice?['ingredient_id'],
      });
      ingredient.clear();
      grams.clear();
      preview = null;
    });
  });

  Future<void> _preview() => _run(() async {
    final result = await ref.read(customNutritionApiProvider).preview(_meal());
    if (mounted) setState(() => preview = result);
  });

  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } on FormatException catch (e) {
      if (mounted) {
        setState(
          () => error = switch (e.message) {
            'number' || 'nutrients' => l.planNumberError,
            'ingredient' || 'ingredients' => l.planIngredientError,
            'pending_ingredient' => l.planPendingIngredient,
            'meal_name' => l.planNameError,
            _ => l.customNutritionCheckTheNameNumbersAnd,
          },
        );
      }
    } on Object {
      if (mounted) {
        setState(
          () =>
              error = AppLocalizations.of(context)
                  .customNutritionCouldNotCompleteTheAction2,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> _confirm(String title, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: SingleChildScrollView(child: Text(message)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppLocalizations.of(context).customNutritionCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  AppLocalizations.of(context).customNutritionConfirm,
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _updated() async {
    ref.invalidate(customDayProvider);
    try {
      await ref.read(planSyncProvider).refresh();
      await ref.read(syncTriggerProvider).now();
    } on Object {
      // Persistence succeeded; refresh can be retried separately.
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _submitMeal() async {
    if (!form.currentState!.validate() ||
        ((scheduled || log) && slot == null)) {
      setState(
        () => error = (scheduled || log) && slot == null
            ? l.planMissing
            : name.text.trim().isEmpty || name.text.trim().length > 120
            ? l.planNameError
            : l.planPortionError,
      );
      return;
    }
    await _run(() async {
      final meal = _meal();
      final amount = _portion();
      final api = ref.read(customNutritionApiProvider);
      if (widget.inPlan) {
        Navigator.pop(context, <String, dynamic>{
          'meal': meal,
          'slot': slot,
          'servings': amount,
          'clock_time': time,
        });
        return;
      }
      if (widget.addToDay) {
        final change = <String, dynamic>{
          'item': {
            'meal': meal,
            'slot': slot,
            'servings': amount,
            'clock_time': time,
          },
          'replace_item_id': widget.replaceId,
          'acknowledge_warnings': false,
        };
        try {
          await api.changeDay(widget.date, change);
        } on Object catch (e) {
          final warnings = customWarningCodes(e);
          if (warnings.isEmpty) rethrow;
          if (!mounted ||
              !await _confirm(
                AppLocalizations.of(context).customNutritionReviewWarnings,
                warningText(context, warnings),
              )) {
            return;
          }
          change['acknowledge_warnings'] = true;
          await api.changeDay(widget.date, change);
        }
        if (mounted) await _updated();
        return;
      }
      if (save) {
        final saved = await api.saveMeal(meal, id: savedMealId);
        savedMealId = saved['id'] as int;
      }
      if (log) {
        await ref
            .read(loggingRepositoryProvider)
            .logCustomMeal(meal: meal, servings: amount, slot: slot!);
      }
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> _loadMeal() => _run(() async {
    final meals = await ref.read(customNutritionApiProvider).meals();
    if (!mounted) return;
    final selected = await showDialog<Json>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context).customNutritionSavedMeals),
        children: [
          if (meals.isEmpty)
            Text(AppLocalizations.of(context).customNutritionNoSavedMeals),
          for (final meal in meals)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, meal),
              child: Text(meal['name'] as String),
            ),
        ],
      ),
    );
    if (selected == null || !mounted) return;
    setState(() => _fillMeal(selected));
    if (selected['mode'] != 'NAME_ONLY') details.expand();
  });

  void _fillMeal(Json selected) {
    final nutrition = selected['nutrients'] as Map?;
    ingredient.clear();
    grams.clear();

    ingredientMode = selected['mode'] == 'INGREDIENTS';
    ingredients
      ..clear()
      ..addAll((selected['items'] as List? ?? []).map(jsonObject));
    preview = null;
    savedMealId = scheduled ? null : selected['id'] as int?;
    name.text = selected['name'] as String;
    kcal.text = nutrition?['kcal']?.toString() ?? '';
    protein.text = nutrition?['protein_g']?.toString() ?? '';
    carb.text = nutrition?['carb_g']?.toString() ?? '';
    fat.text = nutrition?['fat_g']?.toString() ?? '';
    fiber.text = nutrition?['fiber_g']?.toString() ?? '';
    sodium.text = nutrition?['sodium_mg']?.toString() ?? '';
    sugars.text = nutrition?['sugars_g']?.toString() ?? '';
    saturated.text = nutrition?['saturated_fat_g']?.toString() ?? '';
  }

  Widget field(
    TextEditingController controller,
    String label, {
    bool numeric = false,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      enabled: !busy,
      controller: controller,
      onChanged: (_) {
        if (controller == kcal || preview != null) {
          setState(() => preview = null);
        }
      },
      maxLines: lines,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      decoration: InputDecoration(labelText: label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(
          widget.inPlan
              ? (widget.initialItem == null
                    ? l.planAddMore
                    : l.customNutritionEditReplace)
              : l.customNutritionCustomMeal,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  flat: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        key: const Key('meal-name'),
                        controller: name,
                        enabled: !busy,
                        decoration: InputDecoration(
                          labelText: l.planMealName,
                          hintText: l.planMealHint,
                          errorMaxLines: 3,
                        ),
                        onChanged: (_) {
                          if (preview != null) setState(() => preview = null);
                        },
                        validator: (s) =>
                            s == null ||
                                s.trim().isEmpty ||
                                s.trim().length > 120
                            ? l.planNameError
                            : null,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: busy ? null : _loadMeal,
                          icon: const Icon(Icons.bookmark_border),
                          label: Text(l.customNutritionSavedMeals),
                        ),
                      ),
                      Text(
                        l.planSlot,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final v in customSlots)
                            ChoiceChip(
                              key: Key('slot-$v'),
                              label: Text(slotText(context, v)),
                              selected: slot == v,
                              onSelected: busy
                                  ? null
                                  : (_) => setState(() {
                                      slot = v;
                                      error = null;
                                    }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('servings'),
                        enabled: !busy,
                        controller: servings,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l.customNutritionServings,
                          errorMaxLines: 4,
                        ),
                        validator: (s) {
                          final v = planNumber(s ?? '');
                          return v == null || v < 0.001 || v > 10
                              ? l.planPortionError
                              : null;
                        },
                      ),
                      if (scheduled)
                        Row(
                          children: [
                            Expanded(
                              child: TextButton.icon(
                                icon: const Icon(Icons.schedule),
                                label: Text(
                                  time ?? l.customNutritionOptionalTime,
                                ),
                                onPressed: busy
                                    ? null
                                    : () async {
                                        final t = time;
                                        final picked = await showTimePicker(
                                          context: context,
                                          initialTime: t == null
                                              ? TimeOfDay.now()
                                              : TimeOfDay(
                                                  hour: int.parse(
                                                    t.substring(0, 2),
                                                  ),
                                                  minute: int.parse(
                                                    t.substring(3),
                                                  ),
                                                ),
                                        );
                                        if (picked != null && mounted) {
                                          setState(
                                            () => time =
                                                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
                                          );
                                        }
                                      },
                              ),
                            ),
                            if (time != null)
                              IconButton(
                                tooltip: l.planTimeClear,
                                onPressed: busy
                                    ? null
                                    : () => setState(() => time = null),
                                icon: const Icon(Icons.close),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  flat: true,
                  child: ExpansionTile(
                    controller: details,
                    initiallyExpanded:
                        widget.initialItem != null &&
                        jsonObject(widget.initialItem!['meal'])['mode'] !=
                            'NAME_ONLY',
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    shape: const Border(),
                    title: Text(l.planNutrition),
                    children: [
                      Text(l.customNutritionLeaveUnknownValuesBlankValues),
                      SwitchListTile(
                        value: ingredientMode,
                        onChanged: busy
                            ? null
                            : (v) => setState(() {
                                ingredientMode = v;
                                preview = null;
                              }),
                        title: Text(
                          AppLocalizations.of(context)
                              .customNutritionEnterIngredients,
                        ),
                      ),
                      if (ingredientMode) ...[
                        for (final (index, part) in ingredients.indexed)
                          ListTile(
                            title: Text(part['label'] as String),
                            subtitle: Text("${part['grams']} g"),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: busy
                                  ? null
                                  : () => setState(() {
                                      ingredients.removeAt(index);
                                      preview = null;
                                    }),
                            ),
                          ),
                        field(
                          ingredient,
                          AppLocalizations.of(context)
                              .customNutritionIngredientName,
                        ),
                        field(
                          grams,
                          AppLocalizations.of(context).customNutritionGrams,
                          numeric: true,
                        ),
                        OutlinedButton(
                          onPressed: busy
                              ? null
                              : () => _addIngredient(catalog: true),
                          child: Text(
                            AppLocalizations.of(context)
                                .customNutritionSearchCatalogAndAdd,
                          ),
                        ),
                        TextButton(
                          onPressed: busy
                              ? null
                              : () => _addIngredient(catalog: false),
                          child: Text(
                            AppLocalizations.of(context)
                                .customNutritionAddUnmatchedIngredient,
                          ),
                        ),
                      ] else ...[
                        field(
                          kcal,
                          AppLocalizations.of(context)
                              .customNutritionEnergyKcal,
                          numeric: true,
                        ),
                        field(
                          protein,
                          AppLocalizations.of(context).customNutritionProteinG,
                          numeric: true,
                        ),
                        field(
                          carb,
                          AppLocalizations.of(context).customNutritionCarbsG,
                          numeric: true,
                        ),
                        field(
                          fat,
                          AppLocalizations.of(context).customNutritionFatG,
                          numeric: true,
                        ),
                        field(
                          fiber,
                          AppLocalizations.of(context).customNutritionFiberG,
                          numeric: true,
                        ),
                        field(
                          sodium,
                          AppLocalizations.of(context).customNutritionSodiumMg,
                          numeric: true,
                        ),
                        field(
                          sugars,
                          AppLocalizations.of(context).customNutritionSugarsG,
                          numeric: true,
                        ),
                        field(
                          saturated,
                          AppLocalizations.of(context)
                              .customNutritionSaturatedFatG,
                          numeric: true,
                        ),
                      ],
                      OutlinedButton(
                        onPressed: busy ? null : _preview,
                        child: Text(
                          AppLocalizations.of(context)
                              .customNutritionPreviewPerServingValues,
                        ),
                      ),
                      if (preview != null)
                        Text(
                          "${AppLocalizations.of(context).customNutritionEnergyPerServing}: ${jsonObject(preview!['nutrients'])['kcal'] ?? '—'} kcal · ${preview!['complete'] == true ? AppLocalizations.of(context).customNutritionCompleteData : AppLocalizations.of(context).customNutritionIncompleteData}",
                        ),
                    ],
                  ),
                ),
                if (!ingredientMode && kcal.text.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l.planNoEstimate,
                      style: TextStyle(color: colors.fg2),
                    ),
                  ),
                if (savedMealId != null && !widget.addToDay)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => _run(() async {
                            if (!await _confirm(
                              AppLocalizations.of(context)
                                  .customNutritionDeleteSavedMeal,
                              AppLocalizations.of(context)
                                  .customNutritionPastLogsWillRemain,
                            )) {
                              return;
                            }
                            await ref
                                .read(customNutritionApiProvider)
                                .deleteMeal(savedMealId!);
                            if (context.mounted) Navigator.pop(context);
                          }),
                    child: Text(
                      AppLocalizations.of(context)
                          .customNutritionDeleteFromLibrary,
                    ),
                  ),
                if (!scheduled) ...[
                  SwitchListTile(
                    value: save,
                    onChanged: busy ? null : (v) => setState(() => save = v),
                    title: Text(
                      AppLocalizations.of(context)
                          .customNutritionSaveToMyLibrary,
                    ),
                  ),
                  SwitchListTile(
                    value: log,
                    onChanged: busy ? null : (v) => setState(() => log = v),
                    title: Text(
                      AppLocalizations.of(context).customNutritionLogAsEaten,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error != null)
                Text(error!, style: TextStyle(color: colors.danger)),
              if (busy && ModalRoute.isCurrentOf(context) == true)
                const LinearProgressIndicator(),
              FilledButton(
                key: const Key('meal-done'),
                onPressed: busy || (!scheduled && !save && !log)
                    ? null
                    : _submitMeal,
                child: Text(
                  widget.inPlan ? l.planSaveMeal : l.customNutritionConfirmMeal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String displayAmount(Object? value) =>
    value.toString().replaceFirst(RegExp(r'\.0$'), '');

String slotText(BuildContext context, String slot) => switch (slot) {
  'BREAKFAST' => AppLocalizations.of(context).customNutritionBreakfast,
  'LUNCH' => AppLocalizations.of(context).customNutritionLunch,
  'DINNER' => AppLocalizations.of(context).customNutritionDinner,
  _ => AppLocalizations.of(context).customNutritionSnack,
};

String warningText(BuildContext context, List<String> codes) {
  final l = AppLocalizations.of(context);
  final labels = {
    'ALLERGEN': l.planWarnAllergen,
    'INGREDIENT_SAFETY_UNVERIFIED': l.planWarnMissing,
    'EXCLUDED_INGREDIENT': l.planWarnExcluded,
    'CONDITION_TAG': l.planWarnCondition,
    'HEALTH_LIMITS_UNVERIFIED': l.planWarnLimits,
    'NUTRITION_INCOMPLETE': l.planWarnEnergy,
    'HEALTH_NUTRIENT_UNKNOWN': l.planWarnNutrient,
    'HEALTH_MEAL_LIMIT': l.planWarnMeal,
    'HEALTH_DAY_LIMIT': l.planWarnDay,
  };
  final nutrients = {
    'energy_kcal': l.customNutritionEnergy,
    'protein': l.customNutritionProtein,
    'total_fat': l.customNutritionFat,
    'carbohydrate': l.customNutritionCarbs,
    'sodium': l.customNutritionSodiumMg,
    'sugars': l.customNutritionSugarsG,
    'saturated_fat': l.customNutritionSaturatedFatG,
    'fiber': l.customNutritionFiberG,
  };
  final lines = [l.customNutritionThisIsAUserEntered];
  for (final code in codes) {
    final key = code.split(':').first;
    final detail = code.contains(':') ? code.substring(key.length + 1) : '';
    final label = labels[key] ?? key;
    final value = key.startsWith('HEALTH_')
        ? nutrients[detail] ?? detail
        : detail;
    lines.add(value.isEmpty ? '• $label' : '• $label — $value');
  }
  return lines.join('\n');
}
