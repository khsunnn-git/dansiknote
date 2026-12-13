// 사용자가 설정에서 고르는 "내 기본값". 식단 탭의 안내가 여기에 맞춰 바뀌어요.

enum FastingExperience {
  beginner('처음이에요'),
  experienced('해봤어요');

  const FastingExperience(this.label);

  final String label;
}

enum ExerciseHabit {
  rarely('거의 안 해요'),
  sometimes('가끔 해요'),
  regular('꾸준히 해요');

  const ExerciseHabit(this.label);

  final String label;
}

enum HealthGoal {
  loseWeight('체중 감량'),
  stayHealthy('건강 유지'),
  buildMuscle('근육 키우기');

  const HealthGoal(this.label);

  final String label;
}

class UserProfile {
  const UserProfile({
    this.fastingExperience = FastingExperience.beginner,
    this.exerciseHabit = ExerciseHabit.rarely,
    this.goal = HealthGoal.loseWeight,
  });

  final FastingExperience fastingExperience;
  final ExerciseHabit exerciseHabit;
  final HealthGoal goal;

  bool get isBeginner => fastingExperience == FastingExperience.beginner;
  bool get isActive => exerciseHabit == ExerciseHabit.regular;

  /// 단백질을 더 챙겨야 하는 경우.
  bool get needsMoreProtein =>
      goal == HealthGoal.buildMuscle || exerciseHabit == ExerciseHabit.regular;

  UserProfile copyWith({
    FastingExperience? fastingExperience,
    ExerciseHabit? exerciseHabit,
    HealthGoal? goal,
  }) {
    return UserProfile(
      fastingExperience: fastingExperience ?? this.fastingExperience,
      exerciseHabit: exerciseHabit ?? this.exerciseHabit,
      goal: goal ?? this.goal,
    );
  }

  Map<String, dynamic> toJson() => {
    'fastingExperience': fastingExperience.name,
    'exerciseHabit': exerciseHabit.name,
    'goal': goal.name,
  };

  factory UserProfile.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserProfile();
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.firstWhere((v) => v.name == name, orElse: () => fallback);
    return UserProfile(
      fastingExperience: pick(
        FastingExperience.values,
        json['fastingExperience'],
        FastingExperience.beginner,
      ),
      exerciseHabit: pick(
        ExerciseHabit.values,
        json['exerciseHabit'],
        ExerciseHabit.rarely,
      ),
      goal: pick(HealthGoal.values, json['goal'], HealthGoal.loseWeight),
    );
  }
}
