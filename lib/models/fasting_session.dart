class FastingSession {
  const FastingSession({required this.startedAt, required this.endedAt});

  final DateTime startedAt;
  final DateTime endedAt;

  Duration get duration {
    final difference = endedAt.difference(startedAt);
    return difference.isNegative ? Duration.zero : difference;
  }

  Map<String, dynamic> toJson() {
    return {
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt.toIso8601String(),
    };
  }

  factory FastingSession.fromJson(Map<String, dynamic> json) {
    return FastingSession(
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: DateTime.parse(json['endedAt'] as String),
    );
  }
}
