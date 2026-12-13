class FastingSession {
  const FastingSession({
    required this.startedAt,
    required this.endedAt,
    this.goalHours,
  });

  final DateTime startedAt;
  final DateTime endedAt;

  /// 이 단식을 기록할 당시의 목표 시간. 예전 기록에는 없을 수 있어요.
  final int? goalHours;

  Duration get duration {
    final difference = endedAt.difference(startedAt);
    return difference.isNegative ? Duration.zero : difference;
  }

  int effectiveGoalHours(int fallbackGoalHours) =>
      goalHours ?? fallbackGoalHours;

  bool achievedGoal(int fallbackGoalHours) =>
      duration >= Duration(hours: effectiveGoalHours(fallbackGoalHours));

  bool isSameSession(FastingSession other) =>
      startedAt == other.startedAt && endedAt == other.endedAt;

  Map<String, dynamic> toJson() {
    return {
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt.toIso8601String(),
      if (goalHours != null) 'goalHours': goalHours,
    };
  }

  factory FastingSession.fromJson(Map<String, dynamic> json) {
    return FastingSession(
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: DateTime.parse(json['endedAt'] as String),
      goalHours: json['goalHours'] as int?,
    );
  }
}
