class WeightLog {
  const WeightLog({required this.recordedAt, required this.weightKg});

  final DateTime recordedAt;
  final double weightKg;

  WeightLog copyWith({DateTime? recordedAt, double? weightKg}) {
    return WeightLog(
      recordedAt: recordedAt ?? this.recordedAt,
      weightKg: weightKg ?? this.weightKg,
    );
  }

  Map<String, dynamic> toJson() {
    return {'recordedAt': recordedAt.toIso8601String(), 'weightKg': weightKg};
  }

  factory WeightLog.fromJson(Map<String, dynamic> json) {
    return WeightLog(
      recordedAt: DateTime.parse(json['recordedAt'] as String),
      weightKg: (json['weightKg'] as num).toDouble(),
    );
  }
}
