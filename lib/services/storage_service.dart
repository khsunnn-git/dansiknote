import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/app_storage_data.dart';
import '../models/fasting_session.dart';
import '../models/meal_log.dart';
import '../models/saved_video.dart';
import '../models/weight_log.dart';

class StorageService {
  static const _lastMealKey = 'lastMealTime';
  static const _settingsKey = 'settings';
  static const _weightLogsKey = 'weightLogs';
  static const _fastingHistoryKey = 'fastingHistory';
  static const _mealLogsKey = 'mealLogs';
  static const _savedVideosKey = 'savedVideos';
  static const _hiddenRecipesKey = 'hiddenRecipes';
  static const _recipeMemosKey = 'recipeMemos';

  Future<AppStorageData> loadAppData() async {
    final preferences = await SharedPreferences.getInstance();

    final lastMealRaw = preferences.getString(_lastMealKey);
    final settingsRaw = preferences.getString(_settingsKey);

    return AppStorageData(
      lastMealTime: lastMealRaw == null ? null : DateTime.tryParse(lastMealRaw),
      settings: settingsRaw == null
          ? const AppSettings()
          : AppSettings.fromJson(
              Map<String, dynamic>.from(jsonDecode(settingsRaw) as Map),
            ),
      weightLogs: _decodeList(
        preferences.getString(_weightLogsKey),
        WeightLog.fromJson,
      ),
      fastingHistory: _decodeList(
        preferences.getString(_fastingHistoryKey),
        FastingSession.fromJson,
      ),
      mealLogs: _decodeList(
        preferences.getString(_mealLogsKey),
        MealLog.fromJson,
      ),
      savedVideos: _decodeList(
        preferences.getString(_savedVideosKey),
        SavedVideo.fromJson,
      ),
      hiddenRecipes: preferences.getStringList(_hiddenRecipesKey) ?? const [],
      recipeMemos: _decodeStringMap(preferences.getString(_recipeMemosKey)),
    );
  }

  Future<void> saveAppData(AppStorageData appData) async {
    final preferences = await SharedPreferences.getInstance();

    final tasks = <Future<bool>>[
      if (appData.lastMealTime == null)
        preferences.remove(_lastMealKey)
      else
        preferences.setString(
          _lastMealKey,
          appData.lastMealTime!.toIso8601String(),
        ),
      preferences.setString(
        _settingsKey,
        jsonEncode(appData.settings.toJson()),
      ),
      preferences.setString(
        _weightLogsKey,
        jsonEncode(appData.weightLogs.map((log) => log.toJson()).toList()),
      ),
      preferences.setString(
        _fastingHistoryKey,
        jsonEncode(
          appData.fastingHistory.map((session) => session.toJson()).toList(),
        ),
      ),
      preferences.setString(
        _mealLogsKey,
        jsonEncode(appData.mealLogs.map((log) => log.toJson()).toList()),
      ),
      preferences.setString(
        _savedVideosKey,
        jsonEncode(appData.savedVideos.map((video) => video.toJson()).toList()),
      ),
      preferences.setStringList(_hiddenRecipesKey, appData.hiddenRecipes),
      preferences.setString(_recipeMemosKey, jsonEncode(appData.recipeMemos)),
    ];

    await Future.wait(tasks);
  }

  Future<void> clearAll() async {
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.remove(_lastMealKey),
      preferences.remove(_settingsKey),
      preferences.remove(_weightLogsKey),
      preferences.remove(_fastingHistoryKey),
      preferences.remove(_mealLogsKey),
      preferences.remove(_savedVideosKey),
      preferences.remove(_hiddenRecipesKey),
      preferences.remove(_recipeMemosKey),
    ]);
  }

  Map<String, String> _decodeStringMap(String? rawJson) {
    if (rawJson == null || rawJson.isEmpty) {
      return const {};
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map) {
        return const {};
      }
      return {
        for (final entry in decoded.entries)
          if (entry.value is String) '${entry.key}': entry.value as String,
      };
    } catch (_) {
      return const {};
    }
  }

  List<T> _decodeList<T>(
    String? rawJson,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (rawJson == null || rawJson.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      return const [];
    }

    return decoded
        .whereType<Map>()
        .map((item) => fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
