import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../models/app_settings.dart';
import '../models/app_storage_data.dart';
import '../models/fasting_session.dart';
import '../models/weight_log.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class FastingProvider extends ChangeNotifier {
  FastingProvider({
    required StorageService storageService,
    required NotificationService notificationService,
  }) : _storageService = storageService,
       _notificationService = notificationService;

  static const fastingGoals = [12, 14, 16, 18, 20, 24];

  final StorageService _storageService;
  final NotificationService _notificationService;

  AppSettings _settings = const AppSettings();
  DateTime? _lastMealTime;
  List<WeightLog> _weightLogs = const [];
  List<FastingSession> _fastingHistory = const [];
  String _appVersion = '';
  bool _isInitialized = false;

  Timer? _alignmentTimer;
  Timer? _tickTimer;

  bool get isInitialized => _isInitialized;
  ThemeMode get themeMode => _settings.themeMode;
  AppSettings get settings => _settings;
  DateTime? get lastMealTime => _lastMealTime;
  List<WeightLog> get weightLogs => List.unmodifiable(_weightLogs);
  List<FastingSession> get fastingHistory => List.unmodifiable(_fastingHistory);
  String get appVersion => _appVersion;
  int get selectedGoalHours => _settings.defaultGoalHours;
  bool get hasActiveFast => _lastMealTime != null;
  DateTime? get nextMealTime =>
      _lastMealTime?.add(Duration(hours: selectedGoalHours));

  Duration get fastingDuration {
    if (_lastMealTime == null) {
      return Duration.zero;
    }

    final difference = DateTime.now().difference(_lastMealTime!);
    return difference.isNegative ? Duration.zero : difference;
  }

  double? get currentWeight =>
      _weightLogs.isEmpty ? null : _weightLogs.first.weightKg;

  double get goalProgress {
    final goalMinutes = selectedGoalHours * 60;
    if (goalMinutes == 0) {
      return 0;
    }

    return min(fastingDuration.inMinutes / goalMinutes, 1);
  }

  Future<void> initialize() async {
    final storageData = await _storageService.loadAppData();
    _settings = storageData.settings;
    _lastMealTime = storageData.lastMealTime;
    _weightLogs = [...storageData.weightLogs]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    _fastingHistory = [...storageData.fastingHistory]
      ..sort((a, b) => b.endedAt.compareTo(a.endedAt));

    final packageInfo = await PackageInfo.fromPlatform();
    _appVersion = packageInfo.version;

    _startMinuteTicker();
    await _syncFastingCompletionNotification();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> recordMealNow() async {
    final now = DateTime.now();
    final previousLastMeal = _lastMealTime;

    if (previousLastMeal != null &&
        now.isAfter(previousLastMeal.add(const Duration(minutes: 1)))) {
      _fastingHistory = [
        FastingSession(startedAt: previousLastMeal, endedAt: now),
        ..._fastingHistory,
      ]..sort((a, b) => b.endedAt.compareTo(a.endedAt));
    }

    _lastMealTime = now;
    await _persist();
    await _syncFastingCompletionNotification();
    notifyListeners();
  }

  Future<void> startFastNow() async {
    _lastMealTime = DateTime.now();
    await _persist();
    await _syncFastingCompletionNotification();
    notifyListeners();
  }

  Future<void> finishFastNow() async {
    final startTime = _lastMealTime;
    if (startTime == null) {
      return;
    }

    final now = DateTime.now();
    if (now.isAfter(startTime.add(const Duration(minutes: 1)))) {
      _fastingHistory = [
        FastingSession(startedAt: startTime, endedAt: now),
        ..._fastingHistory,
      ]..sort((a, b) => b.endedAt.compareTo(a.endedAt));
    }

    _lastMealTime = null;
    await _persist();
    await _syncFastingCompletionNotification();
    notifyListeners();
  }

  Future<void> updateLastMealTime(DateTime lastMealTime) async {
    _lastMealTime = lastMealTime;
    await _persist();
    await _syncFastingCompletionNotification();
    notifyListeners();
  }

  Future<void> addWeight(double weightKg, {DateTime? recordedAt}) async {
    _weightLogs = [
      WeightLog(recordedAt: recordedAt ?? DateTime.now(), weightKg: weightKg),
      ..._weightLogs,
    ]..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    await _persist();
    notifyListeners();
  }

  Future<void> updateWeight({
    required WeightLog target,
    required double weightKg,
    required DateTime recordedAt,
  }) async {
    _weightLogs =
        _weightLogs
            .map(
              (log) => log.recordedAt == target.recordedAt
                  ? log.copyWith(weightKg: weightKg, recordedAt: recordedAt)
                  : log,
            )
            .toList()
          ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    await _persist();
    notifyListeners();
  }

  Future<void> deleteWeight(WeightLog target) async {
    _weightLogs =
        _weightLogs.where((log) => log.recordedAt != target.recordedAt).toList()
          ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    await _persist();
    notifyListeners();
  }

  Future<void> deleteFastingSession(FastingSession target) async {
    _fastingHistory =
        _fastingHistory
            .where(
              (session) =>
                  session.startedAt != target.startedAt ||
                  session.endedAt != target.endedAt,
            )
            .toList()
          ..sort((a, b) => b.endedAt.compareTo(a.endedAt));

    await _persist();
    notifyListeners();
  }

  Future<void> setGoalHours(int goalHours) async {
    _settings = _settings.copyWith(defaultGoalHours: goalHours);
    await _persist();
    await _syncFastingCompletionNotification();
    notifyListeners();
  }

  Future<void> setThemePreference(AppThemePreference themePreference) async {
    _settings = _settings.copyWith(themePreference: themePreference);
    await _persist();
    notifyListeners();
  }

  Future<void> resetAllData() async {
    _settings = const AppSettings();
    _lastMealTime = null;
    _weightLogs = const [];
    _fastingHistory = const [];

    await _storageService.clearAll();
    await _persist();
    await _syncFastingCompletionNotification();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storageService.saveAppData(
      AppStorageData(
        lastMealTime: _lastMealTime,
        settings: _settings,
        weightLogs: _weightLogs,
        fastingHistory: _fastingHistory,
      ),
    );
  }

  Future<void> _syncFastingCompletionNotification() async {
    final startTime = _lastMealTime;
    if (startTime == null) {
      await _notificationService.cancelFastingCompletionNotification();
      return;
    }

    final scheduledAt = startTime.add(Duration(hours: selectedGoalHours));
    if (!scheduledAt.isAfter(DateTime.now())) {
      await _notificationService.cancelFastingCompletionNotification();
      return;
    }

    await _notificationService.scheduleFastingCompletionNotification(
      scheduledAt: scheduledAt,
      goalHours: selectedGoalHours,
    );
  }

  void _startMinuteTicker() {
    _alignmentTimer?.cancel();
    _tickTimer?.cancel();

    final now = DateTime.now();
    final millisecondsUntilNextSecond = 1000 - now.millisecond;
    _alignmentTimer = Timer(
      Duration(milliseconds: millisecondsUntilNextSecond),
      () {
        notifyListeners();
        _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          notifyListeners();
        });
      },
    );
  }

  @override
  void dispose() {
    _alignmentTimer?.cancel();
    _tickTimer?.cancel();
    super.dispose();
  }
}
