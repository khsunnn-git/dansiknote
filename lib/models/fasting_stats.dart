import 'dart:math' as math;

import 'fasting_session.dart';

DateTime dateOnly(DateTime dateTime) =>
    DateTime(dateTime.year, dateTime.month, dateTime.day);

class DailyFasting {
  const DailyFasting({
    required this.day,
    required this.longest,
    required this.goalHours,
    required this.achieved,
  });

  final DateTime day;
  final Duration longest;
  final int goalHours;
  final bool achieved;

  bool get hasRecord => longest > Duration.zero;
}

/// 단식 기록에서 사용자에게 중요한 지표를 계산해요.
/// 단식은 끝난 날짜(endedAt)를 기준으로 하루에 묶어요.
class FastingStats {
  FastingStats._({
    required this.now,
    required this.fallbackGoalHours,
    required Map<DateTime, DailyFasting> byDay,
    required this.currentStreak,
    required this.longestStreak,
    required this.averageLast7Days,
    required this.achievementRateLast7Days,
    required this.sessionCountLast7Days,
    required this.totalCompleted,
    required this.lastSession,
  }) : _byDay = byDay;

  factory FastingStats.compute({
    required List<FastingSession> sessions,
    required int fallbackGoalHours,
    DateTime? activeStart,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final byDay = <DateTime, DailyFasting>{};

    for (final session in sessions) {
      final day = dateOnly(session.endedAt);
      final goal = session.effectiveGoalHours(fallbackGoalHours);
      final achieved = session.achievedGoal(fallbackGoalHours);
      final existing = byDay[day];
      byDay[day] = DailyFasting(
        day: day,
        longest: existing == null || session.duration > existing.longest
            ? session.duration
            : existing.longest,
        goalHours: existing == null || session.duration > existing.longest
            ? goal
            : existing.goalHours,
        achieved: (existing?.achieved ?? false) || achieved,
      );
    }

    // 진행 중인 단식이 이미 목표를 넘겼다면 오늘은 달성한 날로 봐요.
    final achievedDays = byDay.values
        .where((day) => day.achieved)
        .map((day) => day.day)
        .toSet();
    if (activeStart != null &&
        current.difference(activeStart) >= Duration(hours: fallbackGoalHours)) {
      achievedDays.add(dateOnly(current));
    }

    final today = dateOnly(current);
    var cursor = achievedDays.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    var currentStreak = 0;
    while (achievedDays.contains(cursor)) {
      currentStreak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    final sortedDays = achievedDays.toList()..sort();
    var longestStreak = 0;
    var run = 0;
    DateTime? previous;
    for (final day in sortedDays) {
      if (previous != null &&
          DateTime(previous.year, previous.month, previous.day + 1) == day) {
        run++;
      } else {
        run = 1;
      }
      longestStreak = math.max(longestStreak, run);
      previous = day;
    }

    final weekStart = today.subtract(const Duration(days: 6));
    final recent = sessions
        .where((session) => !session.endedAt.isBefore(weekStart))
        .toList();
    final averageLast7Days = recent.isEmpty
        ? null
        : Duration(
            seconds:
                recent
                    .map((session) => session.duration.inSeconds)
                    .reduce((a, b) => a + b) ~/
                recent.length,
          );
    final achievementRate = recent.isEmpty
        ? null
        : recent
                  .where((session) => session.achievedGoal(fallbackGoalHours))
                  .length /
              recent.length;

    FastingSession? lastSession;
    for (final session in sessions) {
      if (lastSession == null || session.endedAt.isAfter(lastSession.endedAt)) {
        lastSession = session;
      }
    }

    return FastingStats._(
      now: current,
      fallbackGoalHours: fallbackGoalHours,
      byDay: byDay,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      averageLast7Days: averageLast7Days,
      achievementRateLast7Days: achievementRate,
      sessionCountLast7Days: recent.length,
      totalCompleted: sessions.length,
      lastSession: lastSession,
    );
  }

  final DateTime now;
  final int fallbackGoalHours;
  final Map<DateTime, DailyFasting> _byDay;
  final int currentStreak;
  final int longestStreak;
  final Duration? averageLast7Days;
  final double? achievementRateLast7Days;
  final int sessionCountLast7Days;
  final int totalCompleted;
  final FastingSession? lastSession;

  DailyFasting dayOf(DateTime date) {
    final day = dateOnly(date);
    return _byDay[day] ??
        DailyFasting(
          day: day,
          longest: Duration.zero,
          goalHours: fallbackGoalHours,
          achieved: false,
        );
  }

  /// 오늘을 포함한 최근 [count]일, 오래된 날부터.
  List<DailyFasting> lastDays(int count) {
    final today = dateOnly(now);
    return List.generate(
      count,
      (index) => dayOf(
        DateTime(today.year, today.month, today.day - (count - 1 - index)),
      ),
    );
  }
}
