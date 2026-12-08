import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/emoji.dart';
import '../../../core/ui/kit.dart';
import '../../plan/data/plan_providers.dart';
import '../../plan/domain/plan.dart';
import '../../plan/presentation/plan_format.dart';
import '../data/cook_with_api.dart';
import '../domain/cook_with.dart';

/// «ماذا أطبخ بما عندي»: pick ingredients (search or common chips), then
/// see safe catalog meals ranked by the server, with what is missing.
class CookWithScreen extends ConsumerStatefulWidget {
  const CookWithScreen({super.key});

  @override
  ConsumerState<CookWithScreen> createState() => _CookWithScreenState();
}

class _CookWithScreenState extends ConsumerState<CookWithScreen> {
  final _query = TextEditingController();
  final _selected = <CookIngredient>[];
  var _suggestions = const <CookIngredient>[];
  CookWithResult? _result;
  var _busy = false;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQuery(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(_search(text.trim()));
    });
  }

  Future<void> _search(String text) async {
    if (text.isEmpty) {
      setState(() => _suggestions = const <CookIngredient>[]);
      return;
    }
    try {
      final found = await ref.read(cookWithApiProvider).search(text);
      if (mounted) {
        setState(() => _suggestions = found);
      }
    } on Object {
      if (mounted) {
        setState(() => _suggestions = const <CookIngredient>[]);
      }
    }
  }

  Future<void> _addCommon(String query) async {
    final failed = AppLocalizations.of(context).cookFailed;
    try {
      final found = await ref.read(cookWithApiProvider).search(query);
      if (found.isNotEmpty) {
        _add(found.first);
      }
    } on Object {
      _say(failed);
    }
  }

  void _add(CookIngredient ingredient) {
    if (!mounted || _selected.contains(ingredient)) {
      return;
    }
    setState(() {
      _selected.add(ingredient);
      _suggestions = const <CookIngredient>[];
      _result = null;
      _query.clear();
    });
  }

  void _say(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _find() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final result = await ref.read(cookWithApiProvider).find(<int>[
        for (final item in _selected) item.id,
      ]);
      if (mounted) {
        setState(() => _result = result);
      }
    } on Object {
      _say(l10n.cookFailed);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _addToPlan(CookMatch match) async {
    final l10n = AppLocalizations.of(context);
    final plan = ref.read(todayPlanProvider).asData?.value;
    final items = <({int planItemId, String slot, bool logged})>[
      for (final item in plan?.items ?? const [])
        (planItemId: item.planItemId, slot: item.slot, logged: item.logged),
    ];
    final target = swapTarget(items, match.slots);
    if (target == null) {
      _say(l10n.cookNoSlot);
      return;
    }
    final slot = items.firstWhere((item) => item.planItemId == target).slot;
    try {
      await ref
          .read(planRepositoryProvider)
          .swap(planItemId: target, mealId: match.mealId);
      _say(
        l10n.cookAdded(
          slotLabel(l10n, slot, ramadan: plan?.isRamadan ?? false),
        ),
      );
    } on PlanRequestException catch (error) {
      _say(error.code == 'SWAP_REJECTED' ? l10n.cookRejected : l10n.cookFailed);
    } on Object {
      _say(l10n.cookFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final common = Localizations.localeOf(context).languageCode == 'ar'
        ? commonCookQueriesAr
        : commonCookQueriesEn;
    final result = _result;
    return AppScaffold(
      key: const Key('cook-screen'),
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        foregroundColor: colors.fg,
        title: Text(l10n.cookTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Text(l10n.cookIntro, style: TextStyle(color: colors.fg2)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('cook-search'),
              controller: _query,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.cookSearchHint,
              ),
              onChanged: _onQuery,
            ),
            for (final item in _suggestions)
              ListTile(
                key: Key('cook-suggestion-${item.id}'),
                dense: true,
                title: Text(item.name),
                trailing: const Icon(Icons.add_rounded),
                onTap: () => _add(item),
              ),
            const SizedBox(height: 12),
            Text(l10n.cookCommon, style: TextStyle(color: colors.fg3)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final query in common)
                  ActionChip(
                    key: Key('cook-common-$query'),
                    label: Text(query),
                    onPressed: () => unawaited(_addCommon(query)),
                  ),
              ],
            ),
            if (_selected.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              Text(l10n.cookSelected, style: TextStyle(color: colors.fg3)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final item in _selected)
                    InputChip(
                      key: Key('cook-selected-${item.id}'),
                      label: Text(item.name),
                      onDeleted: () => setState(() {
                        _selected.remove(item);
                        _result = null;
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              key: const Key('cook-find'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
              onPressed: _selected.isEmpty || _busy
                  ? null
                  : () => unawaited(_find()),
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Emoji('cooking', size: 20),
              label: Text(l10n.cookFind),
            ),
            if (result != null) ...<Widget>[
              const SizedBox(height: 16),
              if (result.remainingKcal case final int kcal)
                Text(
                  l10n.cookRemaining(formatWhole(context, kcal)),
                  style: TextStyle(color: colors.fg2),
                ),
              const SizedBox(height: 8),
              if (result.matches.isEmpty)
                Text(l10n.cookEmpty, key: const Key('cook-empty'))
              else
                for (final match in result.matches)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _MatchCard(
                      match: match,
                      onOpen: () => context.push('/meals/${match.mealId}'),
                      onAdd: () => unawaited(_addToPlan(match)),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.onOpen,
    required this.onAdd,
  });

  final CookMatch match;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final missing = match.missing;
    return AppCard(
      key: Key('cook-match-${match.mealId}'),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  match.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                l10n.mealKcal(formatWhole(context, match.kcal)),
                style: TextStyle(color: colors.fg2),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.cookHave(
              formatWhole(context, match.haveCount),
              formatWhole(context, match.totalCount),
            ),
            style: TextStyle(color: colors.brand2, fontWeight: FontWeight.w600),
          ),
          Text(
            missing.isEmpty
                ? l10n.cookNothingMissing
                : l10n.cookMissing(missing.join('، ')),
            key: Key('cook-missing-${match.mealId}'),
            style: TextStyle(color: colors.fg2),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: Key('cook-add-${match.mealId}'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
              onPressed: onAdd,
              icon: const Icon(Icons.playlist_add_rounded),
              label: Text(l10n.cookAddToPlan),
            ),
          ),
        ],
      ),
    );
  }
}
