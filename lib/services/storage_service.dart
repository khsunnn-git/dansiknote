import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/app_storage_data.dart';
import '../models/fasting_session.dart';
import '../models/weight_log.dart';

class StorageService {
  static const _lastMealKey = 'lastMealTime';
  static const _settingsKey = 'settings';
  static const _weightLogsKey = 'weightLogs';
  static const _fastingHistoryKey = 'fastingHistory';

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
    ]);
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
