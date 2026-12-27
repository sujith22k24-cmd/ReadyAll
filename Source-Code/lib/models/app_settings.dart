import 'package:flutter/material.dart';

/// User accessibility, display, and optional LAN API URL override settings.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.highContrast = false,
    this.largeTextBoost = false,
    this.activePlanType = 'home',
    this.apiBaseUrlOverride = '',
    this.lastSharedAt,
  });

  final ThemeMode themeMode;
  final bool highContrast;
  final bool largeTextBoost;
  final String activePlanType;
  final String apiBaseUrlOverride;
  final DateTime? lastSharedAt;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? highContrast,
    bool? largeTextBoost,
    String? activePlanType,
    String? apiBaseUrlOverride,
    DateTime? lastSharedAt,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        highContrast: highContrast ?? this.highContrast,
        largeTextBoost: largeTextBoost ?? this.largeTextBoost,
        activePlanType: activePlanType ?? this.activePlanType,
        apiBaseUrlOverride: apiBaseUrlOverride ?? this.apiBaseUrlOverride,
        lastSharedAt: lastSharedAt ?? this.lastSharedAt,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'themeMode': themeMode.name,
        'highContrast': highContrast,
        'largeTextBoost': largeTextBoost,
        'activePlanType': activePlanType,
        'apiBaseUrlOverride': apiBaseUrlOverride,
        'lastSharedAt': lastSharedAt?.toIso8601String(),
      };

  factory AppSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AppSettings();
    final String modeName = json['themeMode']?.toString() ?? 'system';
    final ThemeMode mode = ThemeMode.values.firstWhere(
      (ThemeMode m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      themeMode: mode,
      highContrast: json['highContrast'] as bool? ?? false,
      largeTextBoost: json['largeTextBoost'] as bool? ?? false,
      activePlanType: json['activePlanType']?.toString() ?? 'home',
      apiBaseUrlOverride: json['apiBaseUrlOverride']?.toString() ?? '',
      lastSharedAt: DateTime.tryParse(json['lastSharedAt']?.toString() ?? ''),
    );
  }
}
