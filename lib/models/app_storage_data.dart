import 'app_settings.dart';
import 'fasting_session.dart';
import 'weight_log.dart';

class AppStorageData {
  const AppStorageData({
    this.lastMealTime,
    this.settings = const AppSettings(),
    this.weightLogs = const [],
    this.fastingHistory = const [],
  });

  final DateTime? lastMealTime;
  final AppSettings settings;
  final List<WeightLog> weightLogs;
  final List<FastingSession> fastingHistory;
}
