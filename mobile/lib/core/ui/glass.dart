import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'kit.dart';

/// A restrained glass-inspired finish for solid navigation surfaces.
///
/// The navigation bar sits below the page, so a backdrop blur there would
/// add rendering work without revealing page content. Keep both gradient
/// stops opaque for predictable contrast, and reuse the current theme.
BoxDecoration softGlassSurfaceDecoration(
  AppColors colors, {
  required double radius,
}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        colors.surface,
        mixColor(colors.brand, 0.04, colors.surface2),
      ],
    ),
    border: Border.all(color: colors.line),
    boxShadow: softShadow(colors),
  );
}

/// The glossy selection lens, using the existing accent in both themes.
BoxDecoration softGlassSelectionDecoration(
  AppColors colors, {
  required double radius,
}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[
        mixColor(colors.brand, 0.08, colors.surface),
        mixColor(colors.brand, 0.13, colors.surface),
      ],
    ),
    border: Border.all(color: mixColor(colors.brand, 0.15, colors.line)),
  );
}
