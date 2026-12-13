import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../models/app_settings.dart';
import '../models/app_storage_data.dart';
import '../models/fasting_session.dart';
import '../models/fasting_stats.dart';
import '../models/meal_log.dart';
import '../models/saved_video.dart';
import '../models/user_profile.dart';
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
  List<MealLog> _mealLogs = const [];
  List<SavedVideo> _savedVideos = const [];
  List<String> _hiddenRecipes = const [];
  Map<String, String> _recipeMemos = const {};
  String _appVersion = '';
  bool _isInitialized = false;

  Timer? _alignmentTimer;
  Timer? _tickTimer;

  bool get isInitialized => _isInitialized;
  ThemeMode get themeMode => _settings.themeMode;
  AppSettings get settings => _settings;
  UserProfile get profile => _settings.profile;
  DateTime? get lastMealTime => _lastMealTime;
  List<WeightLog> get weightLogs => List.unmodifiable(_weightLogs);
  List<FastingSession> get fastingHistory => List.unmodifiable(_fastingHistory);
  List<MealLog> get mealLogs => List.unmodifiable(_mealLogs);

  /// 직접 저장한 영상 레시피, 최근 저장한 것부터.
  List<SavedVideo> get savedVideos => List.unmodifiable(_savedVideos);

  /// 목록에서 지운 기본(박용우) 레시피 이름.
  List<String> get hiddenRecipes => List.unmodifiable(_hiddenRecipes);

  /// 레시피 key로 사용자가 적은 메모를 찾아요. 없으면 null.
  String? recipeMemo(String key) => _recipeMemos[key];
  String get appVersion => _appVersion;

  /// 그 날짜에 먹은 기록, 이른 시간부터.
  List<MealLog> mealLogsOn(DateTime day) =>
      _mealLogs
          .where(
            (log) =>
                log.eatenAt.year == day.year &&
                log.eatenAt.month == day.month &&
                log.eatenAt.day == day.day,
          )
          .toList()
        ..sort((a, b) => a.eatenAt.compareTo(b.eatenAt));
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

  /// 시뮬레이터 시연용: --dart-define=DEMO_DATA=true 로 실행하면
  /// 저장소를 건드리지 않고 예시 기록을 보여줘요.
  static const _useDemoData = bool.fromEnvironment('DEMO_DATA');

  FastingStats get stats => FastingStats.compute(
    sessions: _fastingHistory,
    fallbackGoalHours: selectedGoalHours,
    activeStart: _lastMealTime,
  );

  /// 목표까지 남은 시간. 목표를 넘겼으면 음수 대신 Duration.zero.
  Duration get remainingToGoal {
    final remaining = Duration(hours: selectedGoalHours) - fastingDuration;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// 목표를 넘긴 시간.
  Duration get overGoalDuration {
    final over = fastingDuration - Duration(hours: selectedGoalHours);
    return over.isNegative ? Duration.zero : over;
  }

  /// 0.0 이상, 목표 초과 시 1.0을 넘을 수 있어요.
  double get goalRatio {
    final goalSeconds = selectedGoalHours * 3600;
    if (goalSeconds == 0) {
      return 0;
    }
    return fastingDuration.inSeconds / goalSeconds;
  }

  Future<void> initialize() async {
    final storageData = _useDemoData
        ? _buildDemoData()
        : await _storageService.loadAppData();
    _settings = storageData.settings;
    _lastMealTime = storageData.lastMealTime;
    _weightLogs = [...storageData.weightLogs]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    _fastingHistory = [...storageData.fastingHistory]
      ..sort((a, b) => b.endedAt.compareTo(a.endedAt));
    _mealLogs = [...storageData.mealLogs];
    _savedVideos = [...storageData.savedVideos]
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    _hiddenRecipes = [...storageData.hiddenRecipes];
    _recipeMemos = {...storageData.recipeMemos};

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
        FastingSession(
          startedAt: previousLastMeal,
          endedAt: now,
          goalHours: selectedGoalHours,
        ),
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
    await finishFastAt(DateTime.now());
  }

  Future<void> finishFastAt(DateTime endedAt) async {
    final startTime = _lastMealTime;
    if (startTime == null) {
      return;
    }

    final safeEndedAt = endedAt.isBefore(startTime) ? startTime : endedAt;
    if (safeEndedAt.isAfter(startTime.add(const Duration(minutes: 1)))) {
      _fastingHistory = [
        FastingSession(
          startedAt: startTime,
          endedAt: safeEndedAt,
          goalHours: selectedGoalHours,
        ),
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

  Future<void> saveMealLog(MealLog log) async {
    final exists = _mealLogs.any((item) => item.id == log.id);
    _mealLogs = exists
        ? _mealLogs.map((item) => item.id == log.id ? log : item).toList()
        : [..._mealLogs, log];

    await _persist();
    notifyListeners();
  }

  Future<void> deleteMealLog(MealLog target) async {
    _mealLogs = _mealLogs.where((item) => item.id != target.id).toList();

    await _persist();
    notifyListeners();
  }

  /// 같은 영상이 이미 있으면 제목만 바꿔요.
  Future<void> saveVideo(SavedVideo video) async {
    _savedVideos = [
      video,
      ..._savedVideos.where((item) => item.videoId != video.videoId),
    ];
    await _persist();
    notifyListeners();
  }

  Future<void> hideRecipe(String name) async {
    if (_hiddenRecipes.contains(name)) {
      return;
    }
    _hiddenRecipes = [..._hiddenRecipes, name];
    await _persist();
    notifyListeners();
  }

  /// 메모를 저장해요. 빈 글도 저장해서, 기본 내용을 지운 상태가 유지돼요.
  Future<void> saveRecipeMemo(String key, String memo) async {
    if (_recipeMemos[key] == memo) {
      return;
    }
    _recipeMemos = {..._recipeMemos, key: memo};
    await _persist();
    notifyListeners();
  }

  /// 레시피 하나에 딸린 메모(재료·만드는 법)를 모두 지워요.
  Future<void> deleteRecipeMemos(String key) async {
    _recipeMemos = {
      for (final entry in _recipeMemos.entries)
        if (entry.key != key && !entry.key.startsWith('$key#'))
          entry.key: entry.value,
    };
    await _persist();
    notifyListeners();
  }

  /// [keys]에 든 지운 레시피를 다시 보여줘요. 없으면 모두.
  Future<void> restoreRecipes([Iterable<String>? keys]) async {
    _hiddenRecipes = keys == null
        ? const []
        : _hiddenRecipes.where((key) => !keys.contains(key)).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteVideo(SavedVideo target) async {
    _savedVideos = _savedVideos.where((item) => item.id != target.id).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> updateFastingSessionEnd({
    required FastingSession target,
    required DateTime endedAt,
  }) async {
    _fastingHistory =
        _fastingHistory
            .map(
              (session) => session.isSameSession(target)
                  ? FastingSession(
                      startedAt: session.startedAt,
                      endedAt: endedAt,
                      goalHours: session.goalHours,
                    )
                  : session,
            )
            .toList()
          ..sort((a, b) => b.endedAt.compareTo(a.endedAt));

    await _persist();
    notifyListeners();
  }

  Future<void> deleteFastingSession(FastingSession target) async {
    _fastingHistory = _fastingHistory
        .where((session) => !session.isSameSession(target))
        .toList();

    await _persist();
    notifyListeners();
  }

  Future<void> clearWeightLogs() async {
    _weightLogs = const [];
    await _persist();
    notifyListeners();
  }

  /// 끝난 공복 기록만 지워요. 진행 중인 공복은 그대로 둬요.
  Future<void> clearFastingHistory() async {
    _fastingHistory = const [];
    await _persist();
    notifyListeners();
  }

  Future<void> setGoalHours(int goalHours) async {
    _settings = _settings.copyWith(defaultGoalHours: goalHours);
    await _persist();
    await _syncFastingCompletionNotification();
    notifyListeners();
  }

  Future<void> setProfile(UserProfile profile) async {
    _settings = _settings.copyWith(profile: profile);
    await _persist();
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
    _mealLogs = const [];
    _savedVideos = const [];
    _hiddenRecipes = const [];
    _recipeMemos = const {};

    if (!_useDemoData) {
      await _storageService.clearAll();
    }
    await _persist();
    await _syncFastingCompletionNotification();
    notifyListeners();
  }

  Future<void> _persist() async {
    if (_useDemoData) {
      return;
    }
    await _storageService.saveAppData(
      AppStorageData(
        lastMealTime: _lastMealTime,
        settings: _settings,
        weightLogs: _weightLogs,
        fastingHistory: _fastingHistory,
        mealLogs: _mealLogs,
        savedVideos: _savedVideos,
        hiddenRecipes: _hiddenRecipes,
        recipeMemos: _recipeMemos,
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
      startedAt: startTime,
      scheduledAt: scheduledAt,
      goalHours: selectedGoalHours,
    );
  }

  AppStorageData _buildDemoData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // 최근 약 3주간의 단식 기록 (시작 시각 기준 전날 저녁 → 다음날 낮 종료)
    const durationsHours = <double>[
      16.4,
      17.1,
      15.2,
      16.0,
      18.3,
      16.6,
      0,
      14.5,
      16.2,
      16.8,
      17.5,
      0,
      16.1,
      19.0,
      13.6,
      16.3,
      16.9,
      17.2,
      16.5,
      18.1,
    ];
    final sessions = <FastingSession>[];
    for (var i = 0; i < durationsHours.length; i++) {
      final hours = durationsHours[i];
      if (hours == 0) {
        continue;
      }
      final dayOffset = durationsHours.length - i;
      final endedAt = DateTime(
        today.year,
        today.month,
        today.day - dayOffset,
        12 + (i % 3),
        (i * 17) % 60,
      );
      sessions.add(
        FastingSession(
          startedAt: endedAt.subtract(Duration(minutes: (hours * 60).round())),
          endedAt: endedAt,
          goalHours: 16,
        ),
      );
    }

    final weights = <double>[
      62.4,
      62.1,
      61.9,
      62.0,
      61.6,
      61.4,
      61.5,
      61.1,
      60.9,
      60.8,
      60.6,
    ];
    final weightLogs = <WeightLog>[
      for (var i = 0; i < weights.length; i++)
        WeightLog(
          recordedAt: DateTime(
            today.year,
            today.month,
            today.day - (weights.length - 1 - i) * 2,
            8,
            10,
          ),
          weightKg: weights[i],
        ),
    ];

    return AppStorageData(
      lastMealTime: now.subtract(const Duration(hours: 13, minutes: 42)),
      settings: const AppSettings(defaultGoalHours: 16),
      weightLogs: weightLogs,
      fastingHistory: sessions,
      mealLogs: [
        MealLog(
          id: 'demo-1',
          eatenAt: DateTime(today.year, today.month, today.day, 8, 20),
          type: MealType.breakfast,
          note: '그릭요거트, 베리, 삶은 달걀',
          hasProtein: true,
        ),
        MealLog(
          id: 'demo-2',
          eatenAt: DateTime(today.year, today.month, today.day, 12, 40),
          type: MealType.lunch,
          note: '잡곡밥 반 공기, 닭가슴살 샐러드',
          hasProtein: true,
          hasVeggies: true,
        ),
        MealLog(
          id: 'demo-3',
          eatenAt: DateTime(today.year, today.month, today.day, 15, 30),
          type: MealType.snack,
          note: '라떼, 쿠키 하나',
          hadSweets: true,
        ),
      ],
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
