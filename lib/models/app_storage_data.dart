import 'app_settings.dart';
import 'fasting_session.dart';
import 'meal_log.dart';
import 'saved_video.dart';
import 'weight_log.dart';

class AppStorageData {
  const AppStorageData({
    this.lastMealTime,
    this.settings = const AppSettings(),
    this.weightLogs = const [],
    this.fastingHistory = const [],
    this.mealLogs = const [],
    this.savedVideos = const [],
    this.hiddenRecipes = const [],
    this.recipeMemos = const {},
  });

  final DateTime? lastMealTime;
  final AppSettings settings;
  final List<WeightLog> weightLogs;
  final List<FastingSession> fastingHistory;
  final List<MealLog> mealLogs;
  final List<SavedVideo> savedVideos;

  /// 사용자가 목록에서 지운 기본 레시피 이름.
  final List<String> hiddenRecipes;

  /// 레시피별로 사용자가 적은 메모. 키는 레시피 key.
  final Map<String, String> recipeMemos;
}
