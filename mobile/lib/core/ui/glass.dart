import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'kit.dart';

/// Frosted glass for a single elevated surface such as a modal sheet.
/// Blur stays inside the rounded clip; scrolling cards use gradients only.
/// High contrast and reduced motion both use an opaque, unfiltered surface.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    this.radius = 28,
    this.blur = true,
    this.color,
    super.key,
  });

  final Widget child;
  final double radius;
  final bool blur;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final media = MediaQuery.of(context);
    final frosted = blur && !media.highContrast && !media.disableAnimations;
    final base = color ?? colors.surface;
    final theme = Theme.of(context);
    // Muted labels need the stronger secondary ink over a translucent fill.
    final panelExtensions = Map<Object, ThemeExtension<dynamic>>.of(
      theme.extensions,
    );
    panelExtensions[colors.type] = colors.copyWith(fg3: colors.fg2);
    final panelTheme = theme.copyWith(extensions: panelExtensions.values);
    final content = Material(
      color: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: media.highContrast
                ? colors.fg2
                : Color.lerp(colors.line, colors.surface, 0.4)!,
          ),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              base.withValues(alpha: frosted ? 0.92 : 1),
              Color.lerp(
                base,
                colors.brand,
                0.045,
              )!.withValues(alpha: frosted ? 0.88 : 1),
            ],
          ),
        ),
        child: Theme(data: panelTheme, child: child),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: frosted
          ? BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: content,
            )
          : content,
    );
  }
}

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
