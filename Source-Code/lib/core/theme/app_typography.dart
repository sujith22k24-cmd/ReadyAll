import 'package:flutter/material.dart';

/// Accessible typography scale for ReadyAll designed for high legibility.
abstract final class AppTypography {
  static TextTheme build(ColorScheme colorScheme) {
    final Brightness brightness = colorScheme.brightness;
    final TextTheme base = brightness == Brightness.dark
        ? Typography.material2021().white
        : Typography.material2021().black;
    return base
        .copyWith(
          headlineLarge: base.headlineLarge?.copyWith(
            fontSize: 30,
            height: 1.25,
            fontWeight: FontWeight.w700,
          ),
          headlineMedium: base.headlineMedium?.copyWith(
            fontSize: 24,
            height: 1.3,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: base.titleLarge?.copyWith(
            fontSize: 20,
            height: 1.3,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: base.titleMedium?.copyWith(
            fontSize: 17,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
          bodyMedium: base.bodyMedium?.copyWith(fontSize: 14.5, height: 1.45),
          labelLarge: base.labelLarge?.copyWith(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );
  }
}
