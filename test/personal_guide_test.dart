import 'package:fasting_log/models/app_settings.dart';
import 'package:fasting_log/models/personal_guide.dart';
import 'package:fasting_log/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('기본값은 설정 JSON에 저장되고, 예전 설정은 기본값으로 읽힌다', () {
    const settings = AppSettings(
      profile: UserProfile(
        fastingExperience: FastingExperience.experienced,
        exerciseHabit: ExerciseHabit.regular,
        goal: HealthGoal.buildMuscle,
      ),
    );
    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.profile.exerciseHabit, ExerciseHabit.regular);
    expect(restored.profile.goal, HealthGoal.buildMuscle);
    expect(restored.profile.isBeginner, isFalse);

    final legacy = AppSettings.fromJson({'defaultGoalHours': 16});
    expect(legacy.profile.fastingExperience, FastingExperience.beginner);
    expect(legacy.profile.exerciseHabit, ExerciseHabit.rarely);
  });

  test('초보는 긴 목표일 때만 짧게 시작하기를 권한다', () {
    const beginner = PersonalGuide(UserProfile());
    expect(beginner.suggestsShorterGoal(16), isTrue);
    expect(beginner.suggestsShorterGoal(14), isFalse);
    const experienced = PersonalGuide(
      UserProfile(fastingExperience: FastingExperience.experienced),
    );
    expect(experienced.suggestsShorterGoal(18), isFalse);
  });

  test('운동 습관에 따라 운동 내용이 달라진다', () {
    const rarely = PersonalGuide(UserProfile());
    const regular = PersonalGuide(
      UserProfile(exerciseHabit: ExerciseHabit.regular),
    );
    expect(rarely.exerciseMoves().first.name, '의자 스쿼트');
    expect(regular.exerciseMoves().first.name, '스쿼트');
    expect(regular.exerciseLevels().first.title, '단식하는 날');
    expect(regular.plateRules()[1].title, contains('하나 반'));
    expect(rarely.plateRules()[1].title, '손바닥만큼 단백질');
  });
}
