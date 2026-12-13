import 'package:fasting_log/models/fasting_session.dart';
import 'package:fasting_log/models/fasting_stats.dart';
import 'package:flutter_test/flutter_test.dart';

FastingSession _session(DateTime end, double hours, {int goal = 16}) {
  return FastingSession(
    startedAt: end.subtract(Duration(minutes: (hours * 60).round())),
    endedAt: end,
    goalHours: goal,
  );
}

void main() {
  final now = DateTime(2026, 12, 12, 9);

  test('연속 달성은 오늘 기록이 없으면 어제부터 이어서 센다', () {
    final stats = FastingStats.compute(
      sessions: [
        _session(DateTime(2026, 12, 11, 12), 16.5),
        _session(DateTime(2026, 12, 10, 12), 17),
        _session(DateTime(2026, 12, 9, 12), 14), // 미달
        _session(DateTime(2026, 12, 8, 12), 16),
        _session(DateTime(2026, 12, 7, 12), 16),
        _session(DateTime(2026, 12, 6, 12), 16),
      ],
      fallbackGoalHours: 16,
      now: now,
    );

    expect(stats.currentStreak, 2);
    expect(stats.longestStreak, 3);
    expect(stats.sessionCountLast7Days, 6);
    expect(stats.achievementRateLast7Days, closeTo(5 / 6, 0.001));
    expect(stats.lastSession!.endedAt, DateTime(2026, 12, 11, 12));
  });

  test('진행 중인 단식이 목표를 넘기면 오늘도 연속에 포함된다', () {
    final stats = FastingStats.compute(
      sessions: [_session(DateTime(2026, 12, 11, 12), 16)],
      fallbackGoalHours: 16,
      activeStart: now.subtract(const Duration(hours: 17)),
      now: now,
    );

    expect(stats.currentStreak, 2);
  });

  test('기록이 없으면 평균과 달성률은 null', () {
    final stats = FastingStats.compute(
      sessions: const [],
      fallbackGoalHours: 16,
      now: now,
    );

    expect(stats.averageLast7Days, isNull);
    expect(stats.achievementRateLast7Days, isNull);
    expect(stats.currentStreak, 0);
    expect(stats.lastDays(7).length, 7);
  });
}
