import 'package:flutter/material.dart';

enum AppThemePreference { light, dark }

class AppSettings {
  const AppSettings({
    this.defaultGoalHours = 16,
    this.themePreference = AppThemePreference.light,
  });

  final int defaultGoalHours;
  final AppThemePreference themePreference;

  ThemeMode get themeMode {
    switch (themePreference) {
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  AppSettings copyWith({
    int? defaultGoalHours,
    AppThemePreference? themePreference,
  }) {
    return AppSettings(
      defaultGoalHours: defaultGoalHours ?? this.defaultGoalHours,
      themePreference: themePreference ?? this.themePreference,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'defaultGoalHours': defaultGoalHours,
      'themePreference': themePreference.name,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final themeName = json['themePreference'] as String?;
    final themePreference = AppThemePreference.values.firstWhere(
      (value) => value.name == themeName,
      orElse: () => AppThemePreference.light,
    );

    return AppSettings(
      defaultGoalHours: json['defaultGoalHours'] as int? ?? 16,
      themePreference: themePreference,
    );
  }
}
