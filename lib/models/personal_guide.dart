import 'healthy_eating_guide.dart';
import 'user_profile.dart';

/// "내 기본값"에 맞춰 식단 탭에서 보여줄 안내를 골라요.
class PersonalGuide {
  const PersonalGuide(this.profile);

  final UserProfile profile;

  static const beginnerGoalHours = 12;

  /// 초보인데 목표가 너무 길면 낮추기를 권해요.
  bool suggestsShorterGoal(int goalHours) =>
      profile.isBeginner && goalHours > 14;

  List<GuideTip> tips() {
    final tips = <GuideTip>[];

    if (profile.isBeginner) {
      tips.add(
        const GuideTip(
          '12시간 공복부터 시작해요',
          '저녁 8시에 먹고 아침 8시에 먹으면 12시간이에요. 일주일쯤 편해지면 14시간, 그다음 16시간으로 늘려요.',
        ),
      );
      tips.add(
        const GuideTip(
          '공복 중엔 물·차는 괜찮아요',
          '배고픔이 몰려오면 물이나 따뜻한 차를 마셔요. 어지러우면 무리하지 말고 그날은 끝내요.',
        ),
      );
    } else {
      tips.add(
        const GuideTip(
          '공복이 끝난 첫 끼가 중요해요',
          '단백질과 채소로 시작하고, 단 음식으로 바로 공복을 깨지 않아요.',
        ),
      );
    }

    switch (profile.exerciseHabit) {
      case ExerciseHabit.rarely:
        tips.add(
          const GuideTip(
            '운동은 걷기부터',
            '식후 10분 걷기만 해도 충분히 좋은 시작이에요. 아래 운동 탭에 쉬운 동작을 모아뒀어요.',
          ),
        );
      case ExerciseHabit.sometimes:
        tips.add(
          const GuideTip(
            '운동하는 날을 정해두세요',
            '주 3번 요일을 정해두면 이어가기 쉬워요. 근력운동이 체중을 지키는 데 도움이 돼요.',
          ),
        );
      case ExerciseHabit.regular:
        tips.add(
          const GuideTip(
            '운동은 먹는 시간대에 해요',
            '고강도 운동은 공복이 긴 시간을 피하고, 운동 후 1~2시간 안에 단백질 20~30g을 먹어요.',
          ),
        );
    }

    switch (profile.goal) {
      case HealthGoal.loseWeight:
        tips.add(
          const GuideTip(
            '한 달에 1~2kg이면 충분해요',
            '빨리 빼면 근육이 먼저 빠져요. 체중보다 기록을 이어가는 걸 목표로 해요.',
          ),
        );
      case HealthGoal.stayHealthy:
        tips.add(
          const GuideTip(
            '양보다 구성을 봐요',
            '굳이 덜 먹으려 하지 말고, 끼니마다 단백질과 채소가 있는지만 챙겨요.',
          ),
        );
      case HealthGoal.buildMuscle:
        tips.add(
          const GuideTip(
            '단백질을 끼니마다 넉넉히',
            '체중 1kg당 하루 1.2~1.6g 정도가 흔히 권하는 양이에요. 한 끼에 몰지 말고 나눠 먹어요.',
          ),
        );
    }

    return tips;
  }

  List<GuideTip> plateRules() {
    const base = HealthyEatingGuide.plateRules;
    return [
      base[0],
      profile.needsMoreProtein
          ? const GuideTip(
              '손바닥 하나 반만큼 단백질',
              '운동을 하거나 근육을 키우려면 끼니마다 조금 더 챙겨요. 부족하면 쉐이크로 채워요.',
            )
          : base[1],
      profile.isActive
          ? const GuideTip(
              '운동하는 날은 밥 한 공기까지',
              '운동 전후 끼니에 현미·잡곡, 고구마를 챙기면 힘이 덜 빠져요.',
            )
          : base[2],
      profile.isActive
          ? const GuideTip(
              '물 하루 2L 이상',
              '땀을 많이 흘린 날은 더 마시고, 오래 운동하면 소금 한 꼬집이나 전해질도 챙겨요.',
            )
          : base[3],
    ];
  }

  String get exerciseIntro => switch (profile.exerciseHabit) {
    ExerciseHabit.rarely => HealthyEatingGuide.exerciseIntro,
    ExerciseHabit.sometimes =>
      '걷기에 근력운동을 조금씩 더해요. 근육이 지켜져야 체중이 천천히, 다시 찌지 않게 빠져요.',
    ExerciseHabit.regular => '지금 하던 운동을 이어가면서, 공복 시간과 운동 시간이 겹치지 않게만 조절해요.',
  };

  List<ExerciseLevel> exerciseLevels() => switch (profile.exerciseHabit) {
    ExerciseHabit.rarely => HealthyEatingGuide.exerciseLevels,
    ExerciseHabit.sometimes => const [
      ExerciseLevel(
        title: '이번 달',
        walking: '하루 40~60분 또는 7~8천 보',
        strength: '주 3회, 아래 동작 각 2~3세트',
      ),
      ExerciseLevel(
        title: '더 하고 싶다면',
        walking: '빠르게 걷기 구간을 넣어요',
        strength: '세트당 횟수를 2~3회씩 늘려요',
      ),
    ],
    ExerciseHabit.regular => const [
      ExerciseLevel(
        title: '단식하는 날',
        walking: '걷기·스트레칭 같은 가벼운 운동',
        strength: '고강도는 쉬거나 식사 후로 옮겨요',
      ),
      ExerciseLevel(
        title: '평소 운동하는 날',
        walking: '하던 유산소 그대로',
        strength: '운동 후 1~2시간 안에 단백질 식사',
      ),
    ],
  };

  List<ExerciseMove> exerciseMoves() => switch (profile.exerciseHabit) {
    ExerciseHabit.rarely => HealthyEatingGuide.exerciseMoves,
    ExerciseHabit.sometimes || ExerciseHabit.regular => const [
      ExerciseMove(
        name: '스쿼트',
        dose: '15회',
        how: '발을 어깨너비로 벌리고 엉덩이를 뒤로 빼며 앉았다 일어나요.',
      ),
      ExerciseMove(
        name: '무릎 푸시업',
        dose: '10~12회',
        how: '무릎을 바닥에 대고 몸을 일직선으로 유지하며 팔을 굽혔다 펴요.',
        easier: '힘들면 벽 푸시업으로 바꿔요.',
      ),
      ExerciseMove(
        name: '런지',
        dose: '좌우 10회',
        how: '한 발을 앞으로 내딛고 양 무릎을 90도로 굽혔다 돌아와요.',
      ),
      ExerciseMove(
        name: '글루트 브릿지',
        dose: '15회',
        how: '누워서 무릎을 세우고 엉덩이를 들어 2초 버텼다 내려요.',
      ),
      ExerciseMove(
        name: '플랭크',
        dose: '30초',
        how: '팔꿈치와 발끝으로 버티며 몸을 일직선으로 유지해요.',
        easier: '무릎을 대고 해도 돼요.',
      ),
    ],
  };

  List<String> exerciseCautions() => [
    if (profile.isActive) '24시간 가까운 긴 공복과 고강도 운동은 같은 날 하지 않아요.',
    ...HealthyEatingGuide.exerciseCautions,
  ];
}
