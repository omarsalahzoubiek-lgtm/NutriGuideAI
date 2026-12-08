import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/label_form_screen.dart';
import '../data/vision_api.dart';
import 'vision_screen.dart';

/// Photograph a nutrition table, confirm the values, then save the label.
class LabelPhotoScreen extends ConsumerWidget {
  const LabelPhotoScreen({required this.barcode, this.pick, super.key});

  final String barcode;
  final Future<Uint8List?> Function()? pick;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final Uint8List? bytes;
    if (pick != null) {
      bytes = await pick!();
    } else {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      bytes = file == null ? null : await file.readAsBytes();
    }
    if (bytes == null || !context.mounted) {
      return;
    }
    try {
      final read = await ref.read(visionApiProvider).label(compressJpeg(bytes));
      if (!context.mounted) {
        return;
      }
      final kcal = read.per100['energy_kcal'] ?? 0;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => LabelFormScreen(
            barcode: barcode,
            initial: LabelDraft(
              name: read.name,
              kcal: kcal,
              fatG: read.per100['fat_g'],
              satFatG: read.per100['sat_fat_g'],
              sugarsG: read.per100['sugars_g'],
              saltG: read.per100['salt_g'],
              carbsG: read.per100['carbs_g'],
              proteinG: read.per100['protein_g'],
              isDrink: read.isDrink,
            ),
          ),
        ),
      );
    } on VisionException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).visionDisabled)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      key: const Key('label-photo'),
      appBar: AppBar(title: Text(l10n.productPhotoLabel)),
      body: Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.visionGuideBody, style: const TextStyle(fontSize: 16)),
            const Spacer(),
            FilledButton(
              key: const Key('label-photo-camera'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
              onPressed: () =>
                  unawaited(_open(context, ref, ImageSource.camera)),
              child: Text(l10n.visionCamera),
            ),
          ],
        ),
      ),
    );
  }
}
