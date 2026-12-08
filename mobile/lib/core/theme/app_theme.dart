import 'package:flutter/material.dart';

import 'accent.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static const String fontFamily = 'IBM Plex Sans Arabic';

  /// [accent] null keeps the default identity (before sign-in).
  static ThemeData light({AccentPalette? accent}) => _theme(
    Brightness.light,
    accent?.apply(AppColors.light, dark: false) ?? AppColors.light,
  );

  static ThemeData dark({AccentPalette? accent}) => _theme(
    Brightness.dark,
    accent?.apply(AppColors.dark, dark: true) ?? AppColors.dark,
  );

  static ThemeData _theme(Brightness brightness, AppColors colors) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.brand,
          brightness: brightness,
        ).copyWith(
          primary: colors.brand,
          onPrimary: colors.onBrand,
          primaryContainer: colors.brandSoft,
          secondary: colors.signal,
          onSecondary: colors.fg,
          secondaryContainer: colors.signalSoft,
          error: colors.danger,
          onError: brightness == Brightness.light
              ? const Color(0xFFFFFFFF)
              : colors.bg,
          surface: colors.surface,
          onSurface: colors.fg,
          outline: colors.line,
        );
    final typography = brightness == Brightness.light
        ? Typography.material2021().black
        : Typography.material2021().white;
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 50)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
      shape: WidgetStatePropertyAll(rounded),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600),
      ),
    );
    OutlineInputBorder fieldBorder(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.bg,
      fontFamily: fontFamily,
      extensions: <ThemeExtension<dynamic>>[colors],
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.bg,
        foregroundColor: colors.fg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: colors.fg,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonStyle.copyWith(
          side: WidgetStatePropertyAll(BorderSide(color: colors.line)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
      textButtonTheme: TextButtonThemeData(
        style: buttonStyle.copyWith(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(48, 48))),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: fieldBorder(colors.line),
        enabledBorder: fieldBorder(Color.lerp(colors.fg3, colors.line, 0.2)!),
        focusedBorder: fieldBorder(colors.brand, width: 2),
        errorBorder: fieldBorder(colors.danger),
        focusedErrorBorder: fieldBorder(colors.danger, width: 2),
        errorMaxLines: 3,
        helperMaxLines: 3,
        labelStyle: TextStyle(color: colors.fg2),
        hintStyle: TextStyle(color: colors.fg3),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.line),
        ),
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.fg2,
        textColor: colors.fg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: rounded,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.brandSoft,
        side: BorderSide(color: colors.line),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          color: colors.fg2,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.fg,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: colors.surface,
        ),
        actionTextColor: brightness == Brightness.light
            ? AppColors.dark.brand
            : AppColors.light.brand,
        shape: rounded,
      ),
      // `outline` is the faint divider color, too light for an off switch;
      // fg2 keeps the off thumb and track edge at 3:1 or more (#319).
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? null : colors.fg2,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? null : colors.fg2,
        ),
      ),
      textTheme: typography.apply(
        bodyColor: colors.fg,
        displayColor: colors.fg,
        fontFamily: fontFamily,
      ),
    );
  }
}
