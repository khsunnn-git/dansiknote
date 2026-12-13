import 'package:flutter/material.dart';

import 'user_profile.dart';

enum AppThemePreference { light, dark }

class AppSettings {
  const AppSettings({
    this.defaultGoalHours = 16,
    this.themePreference = AppThemePreference.light,
    this.profile = const UserProfile(),
  });

  final int defaultGoalHours;
  final AppThemePreference themePreference;
  final UserProfile profile;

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
    UserProfile? profile,
  }) {
    return AppSettings(
      defaultGoalHours: defaultGoalHours ?? this.defaultGoalHours,
      themePreference: themePreference ?? this.themePreference,
      profile: profile ?? this.profile,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'defaultGoalHours': defaultGoalHours,
      'themePreference': themePreference.name,
      'profile': profile.toJson(),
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
      profile: UserProfile.fromJson(
        json['profile'] is Map
            ? Map<String, dynamic>.from(json['profile'] as Map)
            : null,
      ),
    );
  }
}
