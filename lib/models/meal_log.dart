enum MealType {
  breakfast('아침'),
  lunch('점심'),
  dinner('저녁'),
  snack('간식');

  const MealType(this.label);

  final String label;

  static MealType fromName(String? name) => MealType.values.firstWhere(
    (type) => type.name == name,
    orElse: () => MealType.snack,
  );

  /// 기록하는 시각으로 끼니를 추측해요.
  static MealType guessFor(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 10) return MealType.breakfast;
    if (hour >= 11 && hour < 15) return MealType.lunch;
    if (hour >= 17 && hour < 21) return MealType.dinner;
    return MealType.snack;
  }
}

class MealLog {
  const MealLog({
    required this.id,
    required this.eatenAt,
    required this.type,
    this.note = '',
    this.hasProtein = false,
    this.hasVeggies = false,
    this.hadSweets = false,
  });

  final String id;
  final DateTime eatenAt;
  final MealType type;
  final String note;
  final bool hasProtein;
  final bool hasVeggies;

  /// 단 것이나 밀가루·흰쌀 위주였는지.
  final bool hadSweets;

  MealLog copyWith({
    DateTime? eatenAt,
    MealType? type,
    String? note,
    bool? hasProtein,
    bool? hasVeggies,
    bool? hadSweets,
  }) {
    return MealLog(
      id: id,
      eatenAt: eatenAt ?? this.eatenAt,
      type: type ?? this.type,
      note: note ?? this.note,
      hasProtein: hasProtein ?? this.hasProtein,
      hasVeggies: hasVeggies ?? this.hasVeggies,
      hadSweets: hadSweets ?? this.hadSweets,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'eatenAt': eatenAt.toIso8601String(),
    'type': type.name,
    'note': note,
    'hasProtein': hasProtein,
    'hasVeggies': hasVeggies,
    'hadSweets': hadSweets,
  };

  factory MealLog.fromJson(Map<String, dynamic> json) {
    final eatenAt = DateTime.parse(json['eatenAt'] as String);
    return MealLog(
      id: json['id'] as String? ?? eatenAt.microsecondsSinceEpoch.toString(),
      eatenAt: eatenAt,
      type: MealType.fromName(json['type'] as String?),
      note: json['note'] as String? ?? '',
      hasProtein: json['hasProtein'] as bool? ?? false,
      hasVeggies: json['hasVeggies'] as bool? ?? false,
      hadSweets: json['hadSweets'] as bool? ?? false,
    );
  }
}
