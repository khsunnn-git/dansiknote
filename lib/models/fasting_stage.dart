class FastingStage {
  const FastingStage({
    required this.rangeLabel,
    required this.title,
    required this.details,
    required this.startMinutes,
    this.endMinutes,
  });

  final String rangeLabel;
  final String title;
  final List<String> details;
  final int startMinutes;
  final int? endMinutes;

  bool containsMinutes(int minutes) {
    if (minutes < startMinutes) {
      return false;
    }

    if (endMinutes == null) {
      return true;
    }

    return minutes < endMinutes!;
  }
}

const fastingStages = [
  FastingStage(
    rangeLabel: '0~4시간',
    title: '식후상태',
    startMinutes: 0,
    endMinutes: 4 * 60,
    details: [
      '음식 소화·흡수가 진행되고, 방금 섭취한 에너지가 우선 사용돼요.',
      '혈당이 올라간 뒤 인슐린이 분비되는 단계예요.',
      '포만감이나 졸림을 느낄 수 있어요.',
    ],
  ),
  FastingStage(
    rangeLabel: '4~8시간',
    title: '식사 에너지 사용이 줄어드는 구간',
    startMinutes: 4 * 60,
    endMinutes: 8 * 60,
    details: ['혈당이 점차 안정되고, 몸은 저장된 에너지를 사용하기 시작해요.', '가벼운 허기를 느낄 수 있어요.'],
  ),
  FastingStage(
    rangeLabel: '8~10시간',
    title: '공복 전환 초기 단계',
    startMinutes: 8 * 60,
    endMinutes: 10 * 60,
    details: [
      '인슐린 수치가 낮아지는 방향으로 가면서 지방을 함께 사용하는 비중이 서서히 늘어날 수 있어요.',
      '허기가 간헐적으로 느껴질 수 있어요.',
    ],
  ),
  FastingStage(
    rangeLabel: '10~12시간',
    title: '공복 상태 진입 구간',
    startMinutes: 10 * 60,
    endMinutes: 12 * 60,
    details: [
      '저장된 에너지를 활용하는 흐름이 이어지고, 집중력이 오히려 또렷하게 느껴지는 경우도 있어요.',
      '배고픔은 파도처럼 왔다가 사라질 수 있어요.',
    ],
  ),
  FastingStage(
    rangeLabel: '12~14시간',
    title: '저장 에너지 사용이 더 진행되는 구간',
    startMinutes: 12 * 60,
    endMinutes: 14 * 60,
    details: [
      '몸이 공복 상태에 점차 적응하면서 가볍거나 개운한 느낌을 받는 사람도 있어요.',
      '반대로 추위나 예민함을 느낄 수도 있어요.',
    ],
  ),
  FastingStage(
    rangeLabel: '14~16시간',
    title: '지방 활용 비중이 더 늘어날 수 있는 구간',
    startMinutes: 14 * 60,
    endMinutes: 16 * 60,
    details: [
      '에너지 사용 방식이 점점 바뀌는 흐름이에요.',
      '공복감이 줄었다고 느끼는 경우도 있지만 개인차가 커요.',
      '무리하지 않고 컨디션을 확인하는 것이 중요해요.',
    ],
  ),
  FastingStage(
    rangeLabel: '16~18시간',
    title: '공복 유지 안정 구간 (개인차 큼)',
    startMinutes: 16 * 60,
    endMinutes: 18 * 60,
    details: [
      '일부는 안정감을 느끼기도 하고, 일부는 피로감이나 집중 저하를 느낄 수 있어요.',
      '수분 섭취와 몸 상태 체크가 중요해요.',
    ],
  ),
  FastingStage(
    rangeLabel: '18~20시간',
    title: '긴 공복 구간 진입',
    startMinutes: 18 * 60,
    endMinutes: 20 * 60,
    details: [
      '지방 연료 활용이 늘어나는 흐름이 이어질 수 있어요.',
      '어지러움, 기운 저하가 나타날 수 있으니 무리하지 마세요.',
    ],
  ),
  FastingStage(
    rangeLabel: '20~24시간',
    title: '장시간 공복 구간',
    startMinutes: 20 * 60,
    endMinutes: 24 * 60,
    details: [
      '몸은 에너지 사용을 더 절약하려는 방향으로 갈 수 있어요.',
      '컨디션 변화 폭이 커질 수 있어요.',
      '불편하면 공복을 종료하는 것이 좋아요.',
    ],
  ),
  FastingStage(
    rangeLabel: '24시간 이상',
    title: '주의가 필요한 구간',
    startMinutes: 24 * 60,
    details: [
      '피로감, 집중 저하, 어지러움 등이 나타날 수 있어요.',
      '지속적인 단식은 개인 상황에 따라 신중하게 접근해야 해요.',
    ],
  ),
];
