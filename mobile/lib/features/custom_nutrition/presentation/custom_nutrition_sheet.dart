import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/motion.dart';
import '../../logging/data/logging_providers.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/data/plan_sync.dart';
import '../../plan/domain/plan_dates.dart';
import '../data/custom_nutrition_api.dart';
import '../domain/plan_draft.dart';

Future<void> openCustomNutrition(
  BuildContext context, {
  required String date,
  bool plan = false,
  int? replaceId,
  bool addToDay = false,
}) => showAppSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) =>
      _Editor(date: date, plan: plan, replaceId: replaceId, addToDay: addToDay),
);

class _Editor extends ConsumerStatefulWidget {
  const _Editor({
    required this.date,
    required this.plan,
    required this.addToDay,
    this.replaceId,
  });
  final String date;
  final bool plan;
  final bool addToDay;
  final int? replaceId;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final name = TextEditingController();
  final draft = TextEditingController();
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
  final target = TextEditingController();
  final duration = TextEditingController(text: '1');
  final servings = TextEditingController(text: '1');
  var source = 'USER';
  var slot = 'SNACK';
  var repeat = false;
  var busy = false;
  var save = false;
  var log = true;
  String? time;
  String? error;
  int? savedMealId;
  int? savedPlanId;
  late String start = widget.date;

  @override
  void dispose() {
    for (final controller in [
      name,
      draft,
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
      target,
      duration,
      servings,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _number(TextEditingController c) {
    if (c.text.trim().isEmpty) return null;
    final value = double.tryParse(c.text.trim());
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
        label.length > 120 ||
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
    } on FormatException {
      if (mounted) {
        setState(
          () =>
              error = AppLocalizations.of(context)
                  .customNutritionCheckTheNameNumbersAnd,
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

  Future<void> _submitMeal() => _run(() async {
    final meal = _meal();
    final amount = _portion();
    final api = ref.read(customNutritionApiProvider);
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
          .logCustomMeal(meal: meal, servings: amount, slot: slot);
    }
    if (mounted) Navigator.pop(context);
  });

  Json _plan() {
    final label = name.text.trim();
    final goal = _number(target);
    if (label.isEmpty ||
        label.length > 120 ||
        (goal != null && (goal <= 0 || goal > 10000))) {
      throw const FormatException('plan');
    }
    return {
      'name': label,
      'source': source,
      'target_kcal': goal,
      'days': parsePlanDraft(draft.text),
    };
  }

  Future<void> _savePlan({required bool activate}) => _run(() async {
    final api = ref.read(customNutritionApiProvider);
    final plan = _plan();
    final days = int.tryParse(duration.text);
    if (activate &&
        (days == null ||
            days < 1 ||
            days > 92 ||
            (!repeat && days > (plan['days'] as List).length))) {
      throw const FormatException('duration');
    }
    if (activate) {
      final warnings = await api.warnings(plan);
      if (!mounted ||
          !await _confirm(
            AppLocalizations.of(context).customNutritionActivatePlan,
            '$start · $days\n${warningText(context, warnings)}',
          )) {
        return;
      }
    }
    final saved = await api.savePlan(plan, id: savedPlanId);
    savedPlanId = saved['id'] as int;
    if (activate) {
      final activation = {
        'start_date': start,
        'duration_days': days,
        'repeat': repeat,
        // Always obtain the server's final warnings if they changed.
        'acknowledge_warnings': false,
      };
      try {
        await api.activate(savedPlanId!, activation);
      } on Object catch (e) {
        final codes = customWarningCodes(e);
        if (codes.isEmpty) rethrow;
        if (!mounted ||
            !await _confirm(
              AppLocalizations.of(context).customNutritionConfirmWarnings,
              warningText(context, codes),
            )) {
          return;
        }
        activation['acknowledge_warnings'] = true;
        await api.activate(savedPlanId!, activation);
      }
    }
    if (mounted) await _updated();
  });

  Future<void> _pickImage() => _run(() async {
    if (!await _confirm(
      AppLocalizations.of(context).customNutritionImportPhoto,
      AppLocalizations.of(context).customNutritionThePhotoWillBeSent,
    )) {
      return;
    }
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;
    final bytes = await image.readAsBytes();
    if (bytes.length > 2 * 1024 * 1024) throw const FormatException('image');
    final label = image.name.toLowerCase();
    final mime =
        image.mimeType ??
        (label.endsWith('.png')
            ? 'image/png'
            : label.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg');
    final text = await ref
        .read(customNutritionApiProvider)
        .imageDraft(bytes, mime);
    if (mounted) setState(() => draft.text = text);
  });

  Future<void> _pickPdf() => _run(() async {
    if (!await _confirm(
      AppLocalizations.of(context).customNutritionImportPdf,
      AppLocalizations.of(context).customNutritionUpTo5PagesAnd,
    )) {
      return;
    }
    final pages = await const MethodChannel('nutriguide/plan_pdf')
        .invokeListMethod<Uint8List>('pickPages');
    if (pages == null || pages.isEmpty || !mounted) return;
    final api = ref.read(customNutritionApiProvider);
    final parts = <String>[];
    for (final page in pages) {
      parts.add(await api.imageDraft(page, 'image/jpeg'));
      if (!mounted) return;
    }
    setState(() => draft.text = parts.join('\n\n'));
  });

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
    final nutrition = selected['nutrients'] as Map?;
    setState(() {
      ingredientMode = selected['mode'] == 'INGREDIENTS';
      ingredients
        ..clear()
        ..addAll((selected['items'] as List? ?? []).map(jsonObject));
      preview = null;
      savedMealId = selected['id'] as int;
      name.text = selected['name'] as String;
      kcal.text = nutrition?['kcal']?.toString() ?? '';
      protein.text = nutrition?['protein_g']?.toString() ?? '';
      carb.text = nutrition?['carb_g']?.toString() ?? '';
      fat.text = nutrition?['fat_g']?.toString() ?? '';
      fiber.text = nutrition?['fiber_g']?.toString() ?? '';
      sodium.text = nutrition?['sodium_mg']?.toString() ?? '';
      sugars.text = nutrition?['sugars_g']?.toString() ?? '';
      saturated.text = nutrition?['saturated_fat_g']?.toString() ?? '';
    });
  });

  Future<void> _loadPlan() => _run(() async {
    final plans = await ref.read(customNutritionApiProvider).plans();
    if (!mounted) return;
    final chosen = await showDialog<Json>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context).customNutritionSavedPlans),
        children: [
          if (plans.isEmpty)
            Text(AppLocalizations.of(context).customNutritionNoSavedPlans),
          for (final plan in plans)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, plan),
              child: Text(plan['name'] as String),
            ),
        ],
      ),
    );
    if (chosen == null || !mounted) return;
    final parts = <String>[];
    for (final day in chosen['days'] as List) {
      final lines = <String>[];
      for (final item in day['items'] as List) {
        final meal = item['meal'] as Map;
        final label = meal['name'] as String;
        if (meal['mode'] != 'NAME_ONLY' ||
            item['servings'] != 1 ||
            label.contains('|') ||
            label.contains('\n')) {
          throw const FormatException('complex_template');
        }
        lines.add('${item['clock_time'] ?? ''} | ${item['slot']} | $label');
      }
      parts.add(lines.join('\n'));
    }
    setState(() {
      savedPlanId = chosen['id'] as int;
      name.text = chosen['name'] as String;
      source = chosen['source'] as String;
      target.text = chosen['target_kcal']?.toString() ?? '';
      draft.text = parts.join('\n\n');
    });
  });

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
        if (preview != null) setState(() => preview = null);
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
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.plan
                    ? AppLocalizations.of(context).customNutritionCustomPlan
                    : AppLocalizations.of(context).customNutritionCustomMeal,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (!widget.addToDay)
                TextButton(
                  onPressed: busy
                      ? null
                      : widget.plan
                      ? _loadPlan
                      : _loadMeal,
                  child: Text(
                    AppLocalizations.of(context).customNutritionOpenSavedItems,
                  ),
                ),
              field(name, AppLocalizations.of(context).customNutritionName),
              if (widget.plan) ...[
                DropdownButtonFormField<String>(
                  initialValue: source,
                  items: [
                    DropdownMenuItem(
                      value: 'USER',
                      child: Text(
                        AppLocalizations.of(context).customNutritionPersonal,
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'NUTRITIONIST',
                      child: Text(
                        AppLocalizations.of(context)
                            .customNutritionDietitianUserEntered,
                      ),
                    ),
                  ],
                  onChanged: busy ? null : (v) => setState(() => source = v!),
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)
                      .customNutritionOneMealPerLineBlank,
                ),
                TextButton.icon(
                  onPressed: busy ? null : _pickImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(
                    AppLocalizations.of(context)
                        .customNutritionExtractTextFromPhoto,
                  ),
                ),
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
                  TextButton.icon(
                    onPressed: busy ? null : _pickPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: Text(
                      AppLocalizations.of(context).customNutritionImportPdf,
                    ),
                  ),
                field(
                  draft,
                  AppLocalizations.of(context).customNutritionMealsToReview,
                  lines: 6,
                ),
                field(
                  target,
                  AppLocalizations.of(context)
                      .customNutritionSeparatePlanTargetOptional,
                  numeric: true,
                ),
                OutlinedButton(
                  onPressed: busy
                      ? null
                      : () async {
                          final today = dateOnly(ref.read(planClockProvider)());
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: dateFromIso(start).isBefore(today)
                                ? today
                                : dateFromIso(start),
                            firstDate: today,
                            lastDate: today.add(const Duration(days: 365)),
                          );
                          if (picked != null && mounted) {
                            setState(() => start = isoDate(picked));
                          }
                        },
                  child: Text(
                    '${AppLocalizations.of(context).customNutritionStartDate}: $start',
                  ),
                ),
                field(
                  duration,
                  AppLocalizations.of(context).customNutritionDays192,
                  numeric: true,
                ),
                SwitchListTile(
                  value: repeat,
                  onChanged: busy ? null : (v) => setState(() => repeat = v),
                  title: Text(
                    AppLocalizations.of(context).customNutritionRepeatSchedule,
                  ),
                ),
              ] else ...[
                Text(
                  AppLocalizations.of(context)
                      .customNutritionLeaveUnknownValuesBlankValues,
                ),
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
                    AppLocalizations.of(context).customNutritionIngredientName,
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
                    AppLocalizations.of(context).customNutritionEnergyKcal,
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
                    AppLocalizations.of(context).customNutritionSaturatedFatG,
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
                field(
                  servings,
                  AppLocalizations.of(context).customNutritionServings,
                  numeric: true,
                ),
                DropdownButtonFormField<String>(
                  initialValue: slot,
                  items: [
                    for (final value in customSlots)
                      DropdownMenuItem(
                        value: value,
                        child: Text(slotText(context, value)),
                      ),
                  ],
                  onChanged: busy ? null : (v) => setState(() => slot = v!),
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
                if (widget.addToDay)
                  OutlinedButton(
                    onPressed: busy
                        ? null
                        : () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );
                            if (picked != null && mounted) {
                              setState(
                                () => time =
                                    '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
                              );
                            }
                          },
                    child: Text(
                      time ??
                          AppLocalizations.of(context)
                              .customNutritionOptionalTime,
                    ),
                  )
                else ...[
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
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (busy) const LinearProgressIndicator(),
              if (widget.plan) ...[
                OutlinedButton(
                  onPressed: busy ? null : () => _savePlan(activate: false),
                  child: Text(
                    AppLocalizations.of(context).customNutritionSaveDraftOnly,
                  ),
                ),
                FilledButton(
                  onPressed: busy ? null : () => _savePlan(activate: true),
                  child: Text(
                    AppLocalizations.of(context)
                        .customNutritionSaveAndActivateAfterReview,
                  ),
                ),
              ] else
                FilledButton(
                  onPressed: busy || (!widget.addToDay && !save && !log)
                      ? null
                      : _submitMeal,
                  child: Text(
                    AppLocalizations.of(context).customNutritionConfirmMeal,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String slotText(BuildContext context, String slot) => switch (slot) {
  'BREAKFAST' => AppLocalizations.of(context).customNutritionBreakfast,
  'LUNCH' => AppLocalizations.of(context).customNutritionLunch,
  'DINNER' => AppLocalizations.of(context).customNutritionDinner,
  _ => AppLocalizations.of(context).customNutritionSnack,
};

String warningText(BuildContext context, List<String> codes) {
  final intro = AppLocalizations.of(context).customNutritionThisIsAUserEntered;
  return [intro, ...codes].join('\n');
}
