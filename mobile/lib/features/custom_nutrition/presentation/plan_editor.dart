part of 'custom_nutrition_sheet.dart';

class _PlanEditor extends ConsumerStatefulWidget {
  const _PlanEditor({required this.date});
  final String date;
  @override
  ConsumerState<_PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends ConsumerState<_PlanEditor> {
  final name = TextEditingController();
  final target = TextEditingController();
  final duration = TextEditingController();
  final scroll = ScrollController();
  final days = <List<Json>>[[]];
  int selected = 0;
  int? savedId;
  bool review = false,
      dirty = false,
      busy = false,
      repeat = false,
      expert = false;
  String? error;
  late DateTime start;
  AppLocalizations get l => AppLocalizations.of(context);
  DateTime get today => dateOnly(ref.read(planClockProvider)());
  int? get period {
    if (!repeat) return days.length;
    final count = int.tryParse(latinDigits(duration.text.trim()));
    return count != null && count > days.length && count <= 92 ? count : null;
  }

  double? get goal => planNumber(target.text);
  bool get badGoal =>
      target.text.trim().isNotEmpty &&
      (goal == null || goal! <= 0 || goal! > 10000);
  List<Json> get meals => days[selected];
  int get total => days.fold<int>(0, (n, d) => n + d.length);
  DateTime plus(DateTime from, int count) =>
      DateTime(from.year, from.month, from.day + count);
  String dateLabel(DateTime d) =>
      MaterialLocalizations.of(context).formatFullDate(d);

  @override
  void initState() {
    super.initState();
    final date = dateFromIso(widget.date);
    start = date.isBefore(today) ? today : date;
  }

  @override
  void dispose() {
    name.dispose();
    target.dispose();
    duration.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(VoidCallback edit) {
    setState(() {
      error = null;
      dirty = true;
      edit();
    });
  }

  void go(bool next) {
    FocusScope.of(context).unfocus();
    setState(() {
      review = next;
      error = null;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<bool> _confirm(String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: body.isEmpty ? null : Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.customNutritionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.customNutritionConfirm),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> _leave() async {
    if (busy) return;
    if (review) {
      go(false);
      return;
    }
    if (dirty && !await _confirm(l.planDiscard, '')) return;
    if (mounted) Navigator.pop(context);
  }

  Future<void> _run(
    Future<void> Function() action, {
    bool importing = false,
  }) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } on Object {
      if (mounted) {
        setState(
          () => error = importing
              ? l.planImportFailed
              : l.customNutritionCouldNotCompleteTheAction2,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _edit([int? index]) async {
    if (index == null && meals.length >= 20) {
      setState(() => error = l.planLimit);
      return;
    }
    final result = await Navigator.of(context).push<Json>(
      MaterialPageRoute<Json>(
        fullscreenDialog: true,
        builder: (_) => _Editor(
          date: isoDate(start),
          inPlan: true,
          initialItem: index == null ? null : meals[index],
        ),
      ),
    );
    if (!mounted || result == null) return;
    change(() {
      if (index == null) {
        meals.add(result);
      } else {
        meals[index] = result;
      }
    });
  }

  void _addDay(bool copy) {
    if (days.length >= 31) {
      setState(() => error = l.planLimit);
      return;
    }
    change(() {
      // Each edit returns a new item and recipe, never mutating a copied meal.
      days.add(copy ? meals.map(jsonObject).toList() : <Json>[]);
      selected = days.length - 1;
    });
  }

  Future<void> _removeDay() async {
    if (meals.isNotEmpty &&
        !await _confirm(l.planRemoveDay, '${l.planDayLabel} ${selected + 1}')) {
      return;
    }
    if (mounted) {
      change(() {
        days.removeAt(selected);
        if (selected >= days.length) selected = days.length - 1;
      });
    }
  }

  Future<void> _load() => _run(() async {
    final saved = await ref.read(customNutritionApiProvider).plans();
    if (!mounted) return;
    final p = await showDialog<Json>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.customNutritionSavedPlans),
        children: [
          if (saved.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(l.customNutritionNoSavedPlans),
            ),
          for (final plan in saved)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, plan),
              child: Text(plan['name'] as String),
            ),
        ],
      ),
    );
    if (p == null || !mounted) return;
    if (dirty && !await _confirm(l.planDiscard, p['name'] as String)) return;
    if (!mounted) return;
    final loaded = [
      for (final day in p['days'] as List)
        (jsonObject(day)['items'] as List).map(jsonObject).toList(),
    ];
    setState(() {
      savedId = p['id'] as int;
      days
        ..clear()
        ..addAll(loaded);
      name.text = p['name'] as String;
      expert = p['source'] == 'NUTRITIONIST';
      target.text = p['target_kcal'] == null
          ? ''
          : displayAmount(p['target_kcal']);
      selected = 0;
      repeat = false;
      duration.clear();
      dirty = false;
    });
  });

  Future<void> _chooseImport() async {
    final method = await showAppSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.planSelectSource,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              ListTile(
                key: const Key('paste-plan'),
                leading: const Icon(Icons.content_paste),
                title: Text(l.planPaste),
                onTap: () => Navigator.pop(ctx, 'text'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_outlined),
                title: Text(l.planPhoto),
                onTap: () => Navigator.pop(ctx, 'image'),
              ),
              if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(l.customNutritionImportPdf),
                  onTap: () => Navigator.pop(ctx, 'pdf'),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (method == 'text') await _importText('');
    if (method == 'image') await _pickImage();
    if (method == 'pdf') await _pickPdf();
  }

  Future<void> _importText(String initial) async {
    final replaceEmpty = days.length == 1 && meals.isEmpty;
    final imported = await Navigator.of(context).push<List<Json>>(
      MaterialPageRoute<List<Json>>(
        fullscreenDialog: true,
        builder: (_) => _ImportReview(
          initial: initial,
          existing: replaceEmpty ? 0 : days.length,
        ),
      ),
    );
    if (!mounted || imported == null) return;
    change(() {
      if (replaceEmpty) days.clear();
      selected = days.length;
      for (final day in imported) {
        days.add((day['items'] as List).map(jsonObject).toList());
      }
    });
  }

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
    if (mounted) await _importText(text);
  }, importing: true);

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
    await _importText(parts.join('\n\n'));
  }, importing: true);

  void _review() {
    if (name.text.trim().isEmpty || name.text.trim().length > 120) {
      setState(() => error = l.planNameError);
      scroll.jumpTo(0);
      return;
    }
    for (final (index, day) in days.indexed) {
      if (day.isEmpty ||
          day.any((item) => !customSlots.contains(item['slot']))) {
        setState(() {
          selected = index;
          error =
              '${l.planDayLabel} ${index + 1} — ${day.isEmpty ? l.planEmptyDay : l.planMissing}';
        });
        return;
      }
    }
    go(true);
  }

  Future<void> _save(bool activate) => _run(() async {
    final count = period;
    if (badGoal) {
      setState(() => error = l.planTargetError);
      return;
    }
    if (activate && (count == null || start.isBefore(today))) {
      setState(
        () => error = count == null
            ? l.planDurationError
            : l.customNutritionStartDate,
      );
      return;
    }
    final plan = <String, dynamic>{
      'name': name.text.trim(),
      'source': expert ? 'NUTRITIONIST' : 'USER',
      'target_kcal': goal,
      'days': [
        for (final day in days) {'items': day},
      ],
    };
    final api = ref.read(customNutritionApiProvider);
    final saved = await api.savePlan(plan, id: savedId);
    if (!mounted) return;
    savedId = saved['id'] as int;
    dirty = false;
    if (activate) {
      final payload = <String, dynamic>{
        'start_date': isoDate(start),
        'duration_days': count,
        'repeat': repeat,
        'acknowledge_warnings': false,
      };
      try {
        try {
          await api.activate(savedId!, payload);
        } on Object catch (e) {
          final codes = customWarningCodes(e);
          if (codes.isEmpty) rethrow;
          if (!mounted) return;
          final confirmed = await _confirm(
            l.customNutritionReviewWarnings,
            warningText(context, codes),
          );
          if (!mounted) return;
          if (!confirmed) {
            setState(() => error = l.planDraftPending);
            return;
          }
          await api.activate(savedId!, {
            ...payload,
            'acknowledge_warnings': true,
          });
        }
      } on Object catch (e) {
        if (mounted) {
          setState(
            () => error = isPlanConflict(e)
                ? l.planConflict
                : l.planCheckActivation,
          );
        }
        return;
      }
      if (!mounted) return;
      ref.invalidate(customDayProvider);
      try {
        await ref.read(planSyncProvider).refresh();
        if (mounted) await ref.read(syncTriggerProvider).now();
      } on Object {
        // Activation succeeded. Do not repeat it on a sync failure.
      }
    }
    if (!mounted) return;
    final message = activate ? l.planActiveDone : l.planDraftDone;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    Navigator.pop(context);
  });

  Widget _mealRow(Json item, int index, {bool editable = true}) {
    final slot = item['slot'] as String?;
    final recipe = jsonObject(item['meal']);
    final title = recipe['name'] as String;
    final time = item['clock_time'] as String?;
    final colors = context.appColors;
    final icon = switch (slot) {
      'BREAKFAST' => Icons.wb_twilight,
      'LUNCH' => Icons.light_mode_outlined,
      'DINNER' => Icons.dark_mode_outlined,
      'SNACK' => Icons.local_cafe_outlined,
      _ => Icons.help_outline,
    };
    final description = [
      if (slot == null) l.planMissing else slotText(context, slot),
      if (time != null) '\u2066$time\u2069',
      '${displayAmount(item['servings'])} ${l.customNutritionServings2}',
      if (recipe['mode'] == 'INGREDIENTS')
        l.planByIngredients
      else if (recipe['nutrients'] == null ||
          jsonObject(recipe['nutrients'])['kcal'] == null)
        l.planUnknown
      else
        "${l.customNutritionEnergyPerServing} ${displayAmount(jsonObject(recipe['nutrients'])['kcal'])}",
    ].join(' · ');
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: editable ? () => _edit(index) : null,
            key: editable ? Key('edit-meal-$index') : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: slot == null ? colors.danger : colors.brand,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          description,
                          style: TextStyle(
                            color: slot == null ? colors.danger : colors.fg2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (editable)
                    Icon(Icons.edit_outlined, size: 18, color: colors.brand),
                ],
              ),
            ),
          ),
        ),
        if (editable)
          IconButton(
            tooltip: l.planRemoveMeal,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (await _confirm(l.planRemoveMeal, title) && mounted) {
                change(() => meals.removeAt(index));
              }
            },
          ),
      ],
    );
  }

  Widget _editBody() {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton.icon(
              key: const Key('saved-plans'),
              onPressed: _load,
              icon: const Icon(Icons.bookmarks_outlined),
              label: Text(l.customNutritionSavedPlans),
            ),
            TextButton.icon(
              key: const Key('import-plan'),
              onPressed: _chooseImport,
              icon: const Icon(Icons.file_upload_outlined),
              label: Text(l.planImport),
            ),
          ],
        ),
        AppCard(
          flat: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('plan-name'),
                controller: name,
                onChanged: (_) => change(() {}),
                decoration: InputDecoration(
                  labelText: l.planTitleField,
                  hintText: l.planTitleHint,
                ),
              ),
              if (savedId != null) Text(l.planSavedUpdate),
              const SizedBox(height: 12),
              Text(l.planSource, style: theme.titleSmall),
              Wrap(
                spacing: 8,
                children: [
                  for (final value in [false, true])
                    ChoiceChip(
                      label: Text(value ? l.planExpert : l.planSelf),
                      selected: value == expert,
                      onSelected: (_) => change(() => expert = value),
                    ),
                ],
              ),
              if (expert) Text(l.customNutritionDietitianPlanUserEntered),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(l.planMenu, style: theme.titleMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          children: [
            for (var i = 0; i < days.length; i++)
              ChoiceChip(
                key: Key('plan-day-$i'),
                label: Text('${l.planDayLabel} ${i + 1}'),
                selected: i == selected,
                onSelected: (_) => setState(() {
                  selected = i;
                  error = null;
                }),
              ),
            if (days.length < 31)
              ActionChip(
                key: const Key('add-day'),
                avatar: const Icon(Icons.add),
                label: Text(l.planAddDay),
                onPressed: () => _addDay(false),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AppCard(
          flat: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (meals.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(l.planEmptyDay),
                ),
              for (final (index, item) in meals.indexed) ...[
                if (index > 0) const Divider(),
                _mealRow(item, index),
              ],
              if (meals.length < 20)
                FilledButton.tonalIcon(
                  key: const Key('add-plan-meal'),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.appColors.brandSoft,
                    foregroundColor: context.appColors.brand,
                  ),
                  onPressed: () => _edit(),
                  icon: const Icon(Icons.add),
                  label: Text(l.planAddMore),
                ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (meals.isNotEmpty && days.length < 31)
                    TextButton.icon(
                      key: const Key('copy-day'),
                      onPressed: () => _addDay(true),
                      icon: const Icon(Icons.copy_outlined),
                      label: Text(l.planCopyDay),
                    ),
                  if (days.length > 1)
                    TextButton.icon(
                      onPressed: _removeDay,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l.planRemoveDay),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reviewBody() {
    final theme = Theme.of(context).textTheme;
    final count = period;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          flat: true,
          tint: colors.brand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(name.text.trim(), style: theme.titleLarge),
              Text(
                expert
                    ? l.customNutritionDietitianPlanUserEntered
                    : l.customNutritionPersonalPlan,
              ),
              const SizedBox(height: 6),
              Text(
                '${l.planDayCount}  ${days.length}   ·   ${l.planMealCount}  $total',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          flat: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.planDates, style: theme.titleMedium),
              Text(l.planConfirmPeriod, style: TextStyle(color: colors.fg2)),
              if (expert) Text(l.customNutritionYourEditsAreNotDietitian),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.calendar_today_outlined,
                  color: colors.brand,
                ),
                title: Text(l.customNutritionStartDate),
                subtitle: Text(dateLabel(start)),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () async {
                  final now = today;
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: now,
                    lastDate: plus(now, 365),
                    initialDate: start.isBefore(now) ? now : start,
                  );
                  if (picked != null && mounted) change(() => start = picked);
                },
              ),
              SwitchListTile(
                key: const Key('repeat-plan'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.customNutritionRepeatSchedule),
                value: repeat,
                onChanged: (v) => change(() {
                  repeat = v;
                  if (v && duration.text.isEmpty) {
                    duration.text = (days.length < 7 ? 7 : days.length * 2)
                        .toString();
                  }
                }),
              ),
              if (repeat) ...[
                TextField(
                  key: const Key('duration'),
                  controller: duration,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l.planDuration,
                    errorText: count == null ? l.planDurationError : null,
                    errorMaxLines: 5,
                    helperText: l.planCycle,
                    helperMaxLines: 3,
                  ),
                  onChanged: (_) => change(() {}),
                ),
              ],
              if (count != null)
                Text(
                  '${l.planDuration}  $count\n${l.planEnd}  ${dateLabel(plus(start, count - 1))}',
                  style: theme.titleSmall,
                ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('plan-target'),
                controller: target,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l.planTarget,
                  helperText: l.planTargetHelp,
                  helperMaxLines: 3,
                  errorText: badGoal ? l.planTargetError : null,
                  errorMaxLines: 4,
                ),
                onChanged: (_) => change(() {}),
              ),
            ],
          ),
        ),
        for (final (index, items) in days.indexed) ...[
          const SizedBox(height: 12),
          AppCard(
            flat: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l.planDayLabel} ${index + 1}',
                        style: theme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        selected = index;
                        go(false);
                      },
                      child: Text(l.planEdit),
                    ),
                  ],
                ),
                for (final (i, item) in items.indexed)
                  _mealRow(item, i, editable: false),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return PopScope<void>(
      canPop: !dirty && !review && !busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: colors.bg,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(review ? Icons.arrow_back : Icons.close),
            tooltip: review
                ? MaterialLocalizations.of(context).backButtonTooltip
                : l.customNutritionCancel,
            onPressed: busy ? null : _leave,
          ),
          title: Text(review ? l.planReview : l.customNutritionCustomPlan),
        ),
        body: SafeArea(
          bottom: false,
          child: IgnorePointer(
            ignoring: busy,
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
              child: review ? _reviewBody() : _editBody(),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(error!, style: TextStyle(color: colors.danger)),
                  ),
                if (busy && ModalRoute.isCurrentOf(context) == true)
                  const LinearProgressIndicator(),
                if (review) ...[
                  FilledButton(
                    key: const Key('activate-plan'),
                    onPressed: busy || badGoal || period == null
                        ? null
                        : () => _save(true),
                    child: Text(
                      l.customNutritionSaveAndActivateAfterReview,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  TextButton(
                    key: const Key('save-plan'),
                    onPressed: busy || badGoal ? null : () => _save(false),
                    child: Text(l.customNutritionSaveDraftOnly),
                  ),
                ] else
                  FilledButton(
                    key: const Key('review-plan'),
                    onPressed: busy ? null : _review,
                    child: Text(l.planContinue),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImportReview extends StatefulWidget {
  const _ImportReview({required this.initial, required this.existing});
  final String initial;
  final int existing;
  @override
  State<_ImportReview> createState() => _ImportReviewState();
}

class _ImportReviewState extends State<_ImportReview> {
  late final input = TextEditingController(text: widget.initial);
  String? error;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.customNutritionMealsToReview)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.planImportHelp),
              const SizedBox(height: 14),
              TextField(
                key: const Key('plan-import-text'),
                controller: input,
                minLines: 5,
                maxLines: 10,
                decoration: InputDecoration(
                  hintText: l.planExample,
                  hintMaxLines: 4,
                  errorText: error,
                  errorMaxLines: 5,
                ),
              ),
              if (widget.existing > 0) Text(l.planAppend),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('parse-plan'),
                onPressed: () {
                  try {
                    final result = parsePlanDraft(input.text);
                    if (result.length + widget.existing > 31) {
                      throw const FormatException('days');
                    }
                    Navigator.pop(context, result);
                  } on FormatException catch (e) {
                    setState(
                      () => error = e.offset == null
                          ? l.planImportLimit
                          : '${l.planImportLine} ${e.offset}',
                    );
                  }
                },
                child: Text(l.planParse),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
