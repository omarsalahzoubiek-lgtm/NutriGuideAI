import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as im;
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/kit.dart';
import '../../../core/ui/motion.dart';
import '../../assistant/presentation/ai_consent_screen.dart';
import '../../catalog/domain/dish_icon.dart';
import '../../catalog/domain/meal.dart';
import '../../catalog/presentation/meal_card.dart';
import '../../logging/data/logging_providers.dart';
import '../../plan/presentation/plan_format.dart';
import '../data/vision_api.dart';
import '../data/vision_log.dart';
import '../domain/plate.dart';

final visionApiProvider = Provider<VisionApi>((ref) {
  return VisionApi(ref.watch(dioProvider));
});

/// Camera or gallery, then the analysing and result screens.
class VisionScreen extends ConsumerStatefulWidget {
  const VisionScreen({this.pick, super.key});

  /// Replaces the camera and gallery in tests.
  final Future<Uint8List?> Function()? pick;

  @override
  ConsumerState<VisionScreen> createState() => _VisionScreenState();
}

enum _Phase {
  loading,
  consent,
  guide,
  analysing,
  result,
  notFood,
  disabled,
  quota,
  offline,
  failed,
}

class _VisionScreenState extends ConsumerState<VisionScreen> {
  _Phase _phase = _Phase.loading;
  String? _detail;
  MealVision? _result;
  Uint8List? _photo;
  var _portion = Portion.medium;
  var _showEditor = false;
  int? _selectedMeal;
  late String _slot;
  List<PlateItem> _items = const <PlateItem>[];
  double _originalGrams = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadStatus());
  }

  Future<void> _loadStatus() async {
    try {
      final status = await ref.read(visionApiProvider).status();
      if (!mounted) {
        return;
      }
      setState(() {
        if (!status.enabled || !status.ageOk) {
          _phase = _Phase.disabled;
        } else if (!status.consent) {
          _phase = _Phase.consent;
        } else if (status.visionRemaining <= 0) {
          _phase = _Phase.quota;
          _detail = status.resetsAt;
        } else {
          _phase = _Phase.guide;
        }
      });
    } on VisionException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _phase = error.network ? _Phase.offline : _Phase.failed);
    }
  }

  Future<void> _accept() async {
    try {
      await ref.read(visionApiProvider).consent();
      if (mounted) {
        setState(() => _phase = _Phase.guide);
      }
    } on VisionException {
      if (mounted) {
        setState(() => _phase = _Phase.failed);
      }
    }
  }

  Future<void> _capture(ImageSource source) async {
    final Uint8List? bytes;
    if (widget.pick != null) {
      bytes = await widget.pick!();
    } else {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      bytes = file == null ? null : await file.readAsBytes();
    }
    if (bytes == null || !mounted) {
      return;
    }
    final jpeg = compressJpeg(bytes);
    setState(() {
      _photo = jpeg;
      _phase = _Phase.analysing;
    });
    try {
      final result = await ref.read(visionApiProvider).meal(jpeg);
      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
        _slot = result.slot;
        _items = <PlateItem>[
          for (final item in result.items)
            PlateItem(
              name: item.nameAr.isEmpty ? item.nameEn : item.nameAr,
              grams: item.grams,
              ingredientId: item.ingredientId,
              ingredientLabel: item.ingredientLabel,
            ),
        ];
        _originalGrams = totalGrams(_items);
        _phase = result.isFood ? _Phase.result : _Phase.notFood;
      });
    } on VisionException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _detail = error.detail;
        _phase = switch (error.code) {
          'NETWORK' => _Phase.offline,
          'AI_DISABLED' || 'AI_AGE_RESTRICTED' => _Phase.disabled,
          'AI_QUOTA_EXCEEDED' => _Phase.quota,
          _ => _Phase.failed,
        };
      });
    }
  }

  Future<void> _log() async {
    final result = _result;
    if (result == null) {
      return;
    }
    final factor = portionFactor(_portion);
    final logging = ref.read(loggingRepositoryProvider);
    if (_selectedMeal != null && !_showEditor) {
      final meal = result.candidates.firstWhere(
        (item) => item.mealId == _selectedMeal,
      );
      await logging.logMeal(
        mealId: meal.mealId,
        name: meal.name,
        servings: factor,
        slot: _slot,
        kcalPerServing: meal.nutrition.energyKcal ?? 0,
        proteinPerServing: meal.nutrition.proteinG ?? 0,
        carbPerServing: meal.nutrition.carbsG ?? 0,
        fatPerServing: meal.nutrition.fatG ?? 0,
      );
    } else {
      final name = result.dishNameAr.isEmpty
          ? result.dishNameEn
          : result.dishNameAr;
      await ref
          .read(visionLogProvider)
          .logDish(
            label: name.isEmpty ? 'طبق' : name,
            slot: _slot,
            items: <PlateItem>[
              for (final item in _items)
                item.copyWith(grams: item.grams * factor),
            ],
            kcal: _shown(result.nutrition.energyKcal),
            protein: _shown(result.nutrition.proteinG),
            carbs: _shown(result.nutrition.carbsG),
            fat: _shown(result.nutrition.fatG),
          );
    }
    ref.read(syncTriggerProvider).soon();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  double _shown(double? base) {
    final current = totalGrams(_items) * portionFactor(_portion);
    return scaledTotal(base, _originalGrams, current);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      key: const Key('vision-screen'),
      appBar: AppBar(title: Text(l10n.smartPhotoTitle)),
      body: switch (_phase) {
        _Phase.loading || _Phase.analysing => _Analysing(
          photo: _photo,
          onCancel: () => Navigator.pop(context),
        ),
        _Phase.consent => AiConsentScreen(
          onAccept: _accept,
          onLater: () => Navigator.pop(context),
        ),
        _Phase.guide => _Guide(
          onCamera: () => _capture(ImageSource.camera),
          onGallery: () => _capture(ImageSource.gallery),
        ),
        _Phase.result => _Result(
          result: _result!,
          photo: _photo,
          items: _items,
          portion: _portion,
          slot: _slot,
          showEditor: _showEditor || _result!.candidates.isEmpty,
          selectedMeal: _selectedMeal,
          shown: _shown,
          onPortion: (portion) => setState(() => _portion = portion),
          onSlot: (slot) => setState(() => _slot = slot),
          onSelectMeal: (id) => setState(() {
            _selectedMeal = id;
            _showEditor = false;
          }),
          onNone: () => setState(() => _showEditor = true),
          onGrams: (index, grams) => setState(() {
            _items = <PlateItem>[
              for (var i = 0; i < _items.length; i++)
                i == index ? _items[i].copyWith(grams: grams) : _items[i],
            ];
          }),
          onDelete: (index) => setState(() {
            _items = <PlateItem>[
              for (var i = 0; i < _items.length; i++)
                if (i != index) _items[i],
            ];
          }),
          onMatch: (index, id, label) => setState(() {
            _items = <PlateItem>[
              for (var i = 0; i < _items.length; i++)
                i == index
                    ? _items[i].copyWith(
                        ingredientId: id,
                        ingredientLabel: label,
                      )
                    : _items[i],
            ];
          }),
          onLog:
              _items.any((item) => item.ingredientId == null) &&
                  (_showEditor || _result!.candidates.isEmpty)
              ? null
              : _log,
        ),
        _Phase.notFood => _Message(
          text: l10n.visionNotFood,
          actionKey: const Key('vision-not-food'),
        ),
        _Phase.disabled => _Message(
          text: l10n.visionDisabled,
          actionKey: const Key('vision-disabled'),
        ),
        _Phase.quota => _Message(
          text: l10n.visionQuota(_detail ?? ''),
          actionKey: const Key('vision-quota'),
        ),
        _Phase.offline => _Message(
          text: l10n.visionOffline,
          actionKey: const Key('vision-offline'),
        ),
        _Phase.failed => _Message(
          text: _detail ?? l10n.visionDisabled,
          actionKey: const Key('vision-failed'),
        ),
      },
    );
  }
}

/// Drops EXIF by re-encoding and caps the long edge at 1024 px.
Uint8List compressJpeg(Uint8List bytes) {
  final decoded = im.decodeImage(bytes);
  if (decoded == null) {
    return bytes;
  }
  final baked = im.bakeOrientation(decoded);
  final edge = baked.width > baked.height ? baked.width : baked.height;
  final sized = edge <= 1024
      ? baked
      : im.copyResize(
          baked,
          width: baked.width * 1024 ~/ edge,
          height: baked.height * 1024 ~/ edge,
        );
  return Uint8List.fromList(im.encodeJpg(sized, quality: 80));
}

class _Guide extends StatelessWidget {
  const _Guide({required this.onCamera, required this.onGallery});

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 24),
      child: Column(
        key: const Key('vision-guide'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.visionGuideTitle,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(l10n.visionGuideBody, style: const TextStyle(fontSize: 16)),
          const Spacer(),
          FilledButton.icon(
            key: const Key('vision-camera'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
            onPressed: onCamera,
            icon: const Icon(Icons.photo_camera_rounded),
            label: Text(l10n.visionCamera),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('vision-gallery'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
            onPressed: onGallery,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(l10n.visionGallery),
          ),
        ],
      ),
    );
  }
}

/// Rotates three hints. Reduced motion keeps the first one.
class VisionHints extends StatefulWidget {
  const VisionHints({super.key});

  @override
  State<VisionHints> createState() => _VisionHintsState();
}

class _VisionHintsState extends State<VisionHints> {
  Timer? _timer;
  var _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced || _timer != null) {
      if (reduced) {
        _timer?.cancel();
        _timer = null;
        _index = 0;
      }
      return;
    }
    _timer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (!mounted) {
        return;
      }
      setState(() => _index = (_index + 1) % 3);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hints = <String>[
      l10n.visionHintIngredients,
      l10n.visionHintAmounts,
      l10n.visionHintMatch,
    ];
    return Text(
      hints[_index],
      key: const Key('vision-hint'),
      style: const TextStyle(fontSize: 17),
    );
  }
}

class _Analysing extends StatelessWidget {
  const _Analysing({required this.photo, required this.onCancel});

  final Uint8List? photo;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.all(20),
      child: Column(
        key: const Key('vision-analysing'),
        children: <Widget>[
          if (photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                photo!,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 16),
          const VisionHints(),
          const Spacer(),
          TextButton(
            key: const Key('vision-cancel'),
            onPressed: onCancel,
            child: Text(l10n.visionCancel),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.actionKey});

  final String text;
  final Key actionKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.all(24),
      child: Column(
        key: actionKey,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17),
          ),
        ],
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.result,
    required this.photo,
    required this.items,
    required this.portion,
    required this.slot,
    required this.showEditor,
    required this.selectedMeal,
    required this.shown,
    required this.onPortion,
    required this.onSlot,
    required this.onSelectMeal,
    required this.onNone,
    required this.onGrams,
    required this.onDelete,
    required this.onMatch,
    required this.onLog,
  });

  final MealVision result;
  final Uint8List? photo;
  final List<PlateItem> items;
  final Portion portion;
  final String slot;
  final bool showEditor;
  final int? selectedMeal;
  final double Function(double? base) shown;
  final ValueChanged<Portion> onPortion;
  final ValueChanged<String> onSlot;
  final ValueChanged<int> onSelectMeal;
  final VoidCallback onNone;
  final void Function(int index, double grams) onGrams;
  final ValueChanged<int> onDelete;
  final void Function(int index, int id, String label) onMatch;
  final VoidCallback? onLog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final name = result.dishNameAr.isEmpty
        ? result.dishNameEn
        : result.dishNameAr;
    final confidence = switch (result.confidence) {
      'high' => l10n.visionConfidenceHigh,
      'medium' => l10n.visionConfidenceMedium,
      _ => l10n.visionConfidenceLow,
    };
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
            children: <Widget>[
              if (photo != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    photo!,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const SizedBox.shrink(),
                  ),
                ),
              const SizedBox(height: 10),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                confidence,
                key: const Key('vision-confidence'),
                style: TextStyle(fontSize: 15, color: colors.fg2),
              ),
              if (result.candidates.isNotEmpty && !showEditor) ...<Widget>[
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: <Widget>[
                      for (final meal in result.candidates)
                        SizedBox(
                          width: 280,
                          child: MealCard(
                            meal: MealSummary(
                              mealId: meal.mealId,
                              name: meal.name,
                              kcal: meal.nutrition.energyKcal ?? 0,
                              proteinG: meal.nutrition.proteinG ?? 0,
                              cuisineCode: null,
                              cuisineName: null,
                              tags: const <String>[],
                              iconName: dishIcon(meal.name),
                              liked: selectedMeal == meal.mealId,
                              allergenWarning: !meal.eligible,
                            ),
                            onOpen: () => onSelectMeal(meal.mealId),
                            onHeart: () => onSelectMeal(meal.mealId),
                          ),
                        ),
                    ],
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    key: const Key('vision-none'),
                    onPressed: onNone,
                    child: Text(l10n.visionNoneOfThese),
                  ),
                ),
              ],
              if (showEditor)
                _Editor(
                  items: items,
                  onGrams: onGrams,
                  onDelete: onDelete,
                  onMatch: onMatch,
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  for (final value in Portion.values)
                    ChoiceChip(
                      key: Key('vision-portion-${value.name}'),
                      label: Text(switch (value) {
                        Portion.small => l10n.visionPortionSmall,
                        Portion.medium => l10n.visionPortionMedium,
                        Portion.large => l10n.visionPortionLarge,
                      }),
                      selected: portion == value,
                      onSelected: (_) => onPortion(value),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  for (final value in <String>[
                    'BREAKFAST',
                    'LUNCH',
                    'DINNER',
                    'SNACK',
                  ])
                    ChoiceChip(
                      key: Key('vision-slot-$value'),
                      label: Text(slotLabel(l10n, value)),
                      selected: slot == value,
                      onSelected: (_) => onSlot(value),
                    ),
                ],
              ),
            ],
          ),
        ),
        Material(
          color: colors.surface,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  '${shown(result.nutrition.energyKcal).round()} kcal',
                  key: const Key('vision-kcal'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  result.eligible ? l10n.visionSafe : l10n.visionReview,
                  key: const Key('vision-safety'),
                  style: const TextStyle(fontSize: 15),
                ),
                if (onLog == null)
                  Text(
                    l10n.visionUnmatched,
                    style: TextStyle(fontSize: 15, color: colors.danger),
                  ),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('vision-log'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 52),
                  ),
                  onPressed: onLog,
                  child: Text(l10n.visionLogMeal),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Editor extends ConsumerWidget {
  const _Editor({
    required this.items,
    required this.onGrams,
    required this.onDelete,
    required this.onMatch,
  });

  final List<PlateItem> items;
  final void Function(int index, double grams) onGrams;
  final ValueChanged<int> onDelete;
  final void Function(int index, int id, String label) onMatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      key: const Key('vision-editor'),
      children: <Widget>[
        for (var i = 0; i < items.length; i++)
          _ItemCard(
            index: i,
            item: items[i],
            onGrams: (grams) => onGrams(i, grams),
            onDelete: () => onDelete(i),
            onMatch: () async {
              final picked = await showIngredientSearch(context, ref);
              if (picked != null) {
                onMatch(i, picked.ingredientId, picked.label);
              }
            },
          ),
        Text(l10n.visionAnchorFist, style: const TextStyle(fontSize: 15)),
        Text(l10n.visionAnchorCup, style: const TextStyle(fontSize: 15)),
        Text(l10n.visionAnchorSpoon, style: const TextStyle(fontSize: 15)),
      ],
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.index,
    required this.item,
    required this.onGrams,
    required this.onDelete,
    required this.onMatch,
  });

  final int index;
  final PlateItem item;
  final ValueChanged<double> onGrams;
  final VoidCallback onDelete;
  final VoidCallback onMatch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                key: Key('vision-delete-$index'),
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          TextButton(
            key: Key('vision-match-$index'),
            onPressed: onMatch,
            child: Text(item.ingredientLabel ?? l10n.visionAddIngredient),
          ),
          Slider(
            key: Key('vision-grams-$index'),
            min: 5,
            max: 500,
            value: item.grams.clamp(5, 500),
            onChanged: onGrams,
          ),
          Text('${item.grams.round()} غ', style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}

Future<VisionAlternative?> showIngredientSearch(
  BuildContext context,
  WidgetRef ref,
) {
  return showAppSheet<VisionAlternative>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      return _Search(api: ref.read(visionApiProvider));
    },
  );
}

class _Search extends StatefulWidget {
  const _Search({required this.api});

  final VisionApi api;

  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  final _query = TextEditingController();
  List<VisionAlternative> _hits = const <VisionAlternative>[];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _run(String text) async {
    if (text.trim().length < 2) {
      setState(() => _hits = const <VisionAlternative>[]);
      return;
    }
    try {
      final hits = await widget.api.searchIngredients(text.trim());
      if (mounted && _query.text.trim() == text.trim()) {
        setState(() => _hits = hits);
      }
    } on VisionException {
      if (mounted && _query.text.trim() == text.trim()) {
        setState(() => _hits = const <VisionAlternative>[]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                key: const Key('vision-search'),
                controller: _query,
                decoration: InputDecoration(
                  labelText: l10n.visionAddIngredient,
                ),
                onChanged: (text) => unawaited(_run(text)),
              ),
              for (final hit in _hits)
                ListTile(
                  key: Key('vision-hit-${hit.ingredientId}'),
                  title: Text(hit.label),
                  onTap: () => Navigator.pop(context, hit),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
