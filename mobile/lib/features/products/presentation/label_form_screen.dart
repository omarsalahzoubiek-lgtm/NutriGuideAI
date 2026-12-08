import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/kit.dart';
import '../data/products_providers.dart';
import '../domain/product.dart';

/// Values typed from the nutrition table of a product the lookup did not
/// find. Pops with the graded product.
class LabelFormScreen extends ConsumerStatefulWidget {
  const LabelFormScreen({required this.barcode, this.initial, super.key});

  final String barcode;
  final LabelDraft? initial;

  @override
  ConsumerState<LabelFormScreen> createState() => _LabelFormScreenState();
}

void _fill(TextEditingController controller, double? value) {
  if (value != null) {
    controller.text = value.toString();
  }
}

class _LabelFormScreenState extends ConsumerState<LabelFormScreen> {
  final _name = TextEditingController();
  final _values = <String, TextEditingController>{
    for (final key in <String>[
      'kcal',
      'fat',
      'sat',
      'sugars',
      'salt',
      'carbs',
      'protein',
      'serving',
    ])
      key: TextEditingController(),
  };
  var _drink = false;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) {
      return;
    }
    _name.text = initial.name ?? '';
    _drink = initial.isDrink;
    _fill(_values['kcal']!, initial.kcal);
    _fill(_values['fat']!, initial.fatG);
    _fill(_values['sat']!, initial.satFatG);
    _fill(_values['sugars']!, initial.sugarsG);
    _fill(_values['salt']!, initial.saltG);
    _fill(_values['carbs']!, initial.carbsG);
    _fill(_values['protein']!, initial.proteinG);
    _fill(_values['serving']!, initial.servingG);
  }

  @override
  void dispose() {
    _name.dispose();
    for (final controller in _values.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _number(String key) {
    final text = _values[key]!.text
        .trim()
        .replaceAll('٫', '.')
        .replaceAll(',', '.');
    return text.isEmpty ? null : double.tryParse(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    Widget field(String key, String label, {Key? widgetKey}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          key: widgetKey ?? Key('label-$key'),
          controller: _values[key],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,٫]')),
          ],
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(labelText: label),
        ),
      );
    }

    return AppScaffold(
      key: const Key('label-form'),
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(l10n.labelFormTitle),
        backgroundColor: colors.bg,
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 18, 32),
        children: <Widget>[
          Text(
            widget.barcode,
            textDirection: TextDirection.ltr,
            style: colors.numeric.copyWith(fontSize: 15, color: colors.fg3),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('label-name'),
            controller: _name,
            maxLength: 200,
            style: const TextStyle(fontSize: 16),
            decoration: InputDecoration(labelText: l10n.labelName),
          ),
          SectionHeader(title: l10n.labelFormPer100),
          AppCard(
            child: Column(
              children: <Widget>[
                field('kcal', l10n.labelEnergy),
                field('fat', l10n.labelFat),
                field('sat', l10n.labelSaturates),
                field('sugars', l10n.labelSugars),
                field('salt', l10n.labelSalt),
                field('carbs', l10n.labelCarbs),
                field('protein', l10n.labelProtein),
              ],
            ),
          ),
          const SizedBox(height: 12),
          field('serving', l10n.labelServing),
          SwitchListTile(
            key: const Key('label-drink'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.labelIsDrink,
              style: const TextStyle(fontSize: 16),
            ),
            value: _drink,
            onChanged: (bool value) => setState(() => _drink = value),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                key: const Key('label-error'),
                style: TextStyle(color: colors.danger, fontSize: 15),
              ),
            ),
          FilledButton(
            key: const Key('label-save'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _busy ? null : () => unawaited(_save()),
            child: _busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(l10n.labelSave),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final kcal = _number('kcal');
    if (kcal == null) {
      setState(() => _error = l10n.labelEnergyRequired);
      return;
    }
    final name = _name.text.trim();
    final draft = LabelDraft(
      name: name.isEmpty ? null : name,
      kcal: kcal,
      fatG: _number('fat'),
      satFatG: _number('sat'),
      sugarsG: _number('sugars'),
      saltG: _number('salt'),
      carbsG: _number('carbs'),
      proteinG: _number('protein'),
      servingG: _number('serving'),
      isDrink: _drink,
    );
    if (!draft.valid) {
      setState(() => _error = l10n.labelInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      final product = await ref
          .read(productsRepositoryProvider)
          .saveLabel(widget.barcode, draft);
      navigator.pop(product);
    } on ProductException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = switch (error.code) {
          'NETWORK' => l10n.productOffline,
          'VALIDATION_ERROR' => l10n.labelInvalid,
          _ => l10n.productError,
        };
      });
    }
  }
}
