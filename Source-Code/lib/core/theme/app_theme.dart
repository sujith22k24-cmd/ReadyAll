import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Material 3 light, dark, and high-contrast theme builders for ReadyAll.
abstract final class AppTheme {
  static const double minTouchTarget = 50;
  static const double radius = 14;

  static ThemeData light({bool highContrast = false}) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primarySeed,
      secondary: const Color(0xFF1D4ED8),
      error: AppColors.emergencyLight,
      brightness: Brightness.light,
      contrastLevel: highContrast ? 1.0 : 0.0,
    );
    return _build(scheme, highContrast: highContrast);
  }

  static ThemeData dark({bool highContrast = false}) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primarySeed,
      secondary: const Color(0xFF60A5FA),
      error: AppColors.emergencyDark,
      brightness: Brightness.dark,
      contrastLevel: highContrast ? 1.0 : 0.0,
    );
    return _build(scheme, highContrast: highContrast);
  }

  static ThemeData _build(ColorScheme scheme, {required bool highContrast}) {
    final TextTheme textTheme = AppTypography.build(scheme);
    final RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final Color borderColor =
        highContrast ? scheme.onSurface : scheme.outlineVariant;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: highContrast ? 0 : 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(
            color: borderColor,
            width: highContrast ? 1.8 : 1.0,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: shape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: shape,
          side: BorderSide(
            color: highContrast ? scheme.onSurface : scheme.outline,
            width: highContrast ? 2.0 : 1.2,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: scheme.primary, width: 2.2),
        ),
      ),
    );
  }
}
