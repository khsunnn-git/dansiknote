class FastingStage {
  const FastingStage({
    required this.rangeLabel,
    required this.title,
    required this.details,
    required this.startMinutes,
    required this.referenceIds,
    this.endMinutes,
  });

  final String rangeLabel;
  final String title;
  final List<String> details;
  final int startMinutes;
  final int? endMinutes;
  final List<String> referenceIds;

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

class HealthReference {
  const HealthReference({
    required this.id,
    required this.title,
    required this.citation,
    required this.url,
  });

  final String id;
  final String title;
  final String citation;
  final String url;
}

const fastingStageReferenceMap = <String, HealthReference>{
  'postprandial-glucose': HealthReference(
    id: 'postprandial-glucose',
    title: 'Nutrients 2021 포도당 대사 리뷰',
    citation:
        'Regulation of Postabsorptive and Postprandial Glucose Metabolism by Insulin-Dependent and Insulin-Independent Mechanisms.',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC7825450/',
  ),
  'ghrelin-meal-initiation': HealthReference(
    id: 'ghrelin-meal-initiation',
    title: 'Diabetes 2001 ghrelin 연구',
    citation:
        'A preprandial rise in plasma ghrelin levels suggests a role in meal initiation in humans.',
    url: 'https://pubmed.ncbi.nlm.nih.gov/11473029/',
  ),
  'ghrelin-entrainment': HealthReference(
    id: 'ghrelin-entrainment',
    title: 'Am J Clin Nutr 2008 ghrelin 연구',
    citation:
        'Possible entrainment of ghrelin to habitual meal patterns in humans.',
    url: 'https://pubmed.ncbi.nlm.nih.gov/18187517/',
  ),
  'metabolic-switch': HealthReference(
    id: 'metabolic-switch',
    title: 'Obesity 2018 리뷰 논문',
    citation:
        'Anton SD, Moehl K, Donahoo WT, et al. Flipping the Metabolic Switch: Understanding and Applying the Health Benefits of Fasting.',
    url: 'https://pubmed.ncbi.nlm.nih.gov/29086496/',
  ),
  'if-nejm-review': HealthReference(
    id: 'if-nejm-review',
    title: 'NEJM 2019 리뷰 논문',
    citation:
        'de Cabo R, Mattson MP. Effects of Intermittent Fasting on Health, Aging, and Disease.',
    url: 'https://pubmed.ncbi.nlm.nih.gov/31940711/',
  ),
  'niddk-insulin': HealthReference(
    id: 'niddk-insulin',
    title: 'NIDDK 2023 연구 소개',
    citation: 'How Eating and Fasting Regulate Insulin.',
    url:
        'https://www.niddk.nih.gov/news/archive/2023/how-eating-fasting-regulate-insulin',
  ),
  'starvation-fuel': HealthReference(
    id: 'starvation-fuel',
    title: 'Annu Rev Nutr 2006 연료대사 리뷰',
    citation: 'Fuel metabolism in starvation.',
    url: 'https://pubmed.ncbi.nlm.nih.gov/16848698/',
  ),
  'thermogenesis-fasting': HealthReference(
    id: 'thermogenesis-fasting',
    title: 'J Appl Physiol 2019 체온·에너지소비 연구',
    citation:
        'Core body temperature, energy expenditure, and epinephrine during fasting, eucaloric feeding, and overfeeding in healthy adult men.',
    url: 'https://pubmed.ncbi.nlm.nih.gov/30710573/',
  ),
  'adverse-events-adf': HealthReference(
    id: 'adverse-events-adf',
    title: 'Nutrients 2020 ADF 메타분석',
    citation:
        'Health Effects of Alternate-Day Fasting in Adults: A Systematic Review and Meta-Analysis.',
    url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC7732631/',
  ),
};

List<HealthReference> healthReferencesForIds(List<String> ids) {
  final seen = <String>{};
  final references = <HealthReference>[];

  for (final id in ids) {
    if (seen.add(id)) {
      final reference = fastingStageReferenceMap[id];
      if (reference != null) {
        references.add(reference);
      }
    }
  }

  return references;
}

const featuredHealthReferenceIds = <String>[
  'if-nejm-review',
  'metabolic-switch',
  'niddk-insulin',
];

const fastingStages = [
  FastingStage(
    rangeLabel: '0~4시간',
    title: '식사 에너지 사용 구간',
    startMinutes: 0,
    endMinutes: 4 * 60,
    details: [
      '섭취한 에너지가 우선 사용되는 단계예요',
      '혈당이 올라갔다가 안정되는 과정이에요',
      '아직 공복 상태로 전환되기 전일 수 있어요',
    ],
    referenceIds: ['postprandial-glucose'],
  ),
  FastingStage(
    rangeLabel: '4~8시간',
    title: '저장 에너지 사용 준비 구간',
    startMinutes: 4 * 60,
    endMinutes: 8 * 60,
    details: [
      '식사 에너지 사용이 점차 줄어드는 구간이에요',
      '몸이 저장된 에너지를 활용하기 시작할 수 있어요',
      '지방 사용도 서서히 늘어날 수 있어요',
    ],
    referenceIds: [
      'postprandial-glucose',
      'metabolic-switch',
      'if-nejm-review',
    ],
  ),
  FastingStage(
    rangeLabel: '8~10시간',
    title: '공복 전환 초기 단계',
    startMinutes: 8 * 60,
    endMinutes: 10 * 60,
    details: [
      '공복 상태로 전환되기 시작하는 단계예요',
      '인슐린이 낮아지면서 지방 사용이 늘어날 수 있어요',
      '허기가 간헐적으로 나타날 수 있어요',
    ],
    referenceIds: [
      'metabolic-switch',
      'if-nejm-review',
      'ghrelin-meal-initiation',
    ],
  ),
  FastingStage(
    rangeLabel: '10~12시간',
    title: '공복 상태 진입 구간',
    startMinutes: 10 * 60,
    endMinutes: 12 * 60,
    details: [
      '저장된 에너지를 사용하는 흐름이 이어져요',
      '공복감이 파도처럼 왔다가 사라질 수 있어요',
      '집중력이 유지되거나 또렷해질 수도 있어요',
    ],
    referenceIds: ['metabolic-switch', 'if-nejm-review', 'ghrelin-entrainment'],
  ),
  FastingStage(
    rangeLabel: '12~14시간',
    title: '저장 에너지 사용이 더 진행되는 구간',
    startMinutes: 12 * 60,
    endMinutes: 14 * 60,
    details: [
      '대사 전환이 시작될 수 있는 구간이에요',
      '지방 사용이 늘어나고 케톤체가 생성될 수 있어요',
      '변화는 개인차가 크게 나타날 수 있어요',
    ],
    referenceIds: ['metabolic-switch', 'if-nejm-review', 'starvation-fuel'],
  ),
  FastingStage(
    rangeLabel: '14~16시간',
    title: '지방 활용이 증가하는 구간',
    startMinutes: 14 * 60,
    endMinutes: 16 * 60,
    details: [
      '에너지 사용 방식이 점차 바뀌는 흐름이에요',
      '지방 연료 활용이 증가할 수 있어요',
      '공복감이 줄었다고 느끼는 경우도 있어요',
    ],
    referenceIds: ['metabolic-switch', 'if-nejm-review', 'starvation-fuel'],
  ),
  FastingStage(
    rangeLabel: '16~18시간',
    title: '공복 상태가 유지되는 구간',
    startMinutes: 16 * 60,
    endMinutes: 18 * 60,
    details: [
      '공복 상태가 유지되는 구간이에요',
      '지방 사용이 이어지고 케톤체 변화가 나타날 수 있어요',
      '컨디션은 개인에 따라 다르게 느껴질 수 있어요',
    ],
    referenceIds: ['if-nejm-review', 'starvation-fuel', 'metabolic-switch'],
  ),
  FastingStage(
    rangeLabel: '18~20시간',
    title: '케톤체 증가',
    startMinutes: 18 * 60,
    endMinutes: 20 * 60,
    details: [
      '케톤체 증가가 나타날 수 있는 구간이에요',
      '지방 연료 활용이 더 뚜렷해질 수 있어요',
      '몸 상태를 확인하면서 진행하는 것이 좋아요',
    ],
    referenceIds: ['metabolic-switch', 'if-nejm-review', 'starvation-fuel'],
  ),
  FastingStage(
    rangeLabel: '20~24시간',
    title: '지방 사용이 중심이 되는 구간',
    startMinutes: 20 * 60,
    endMinutes: 24 * 60,
    details: [
      '저장 에너지 의존이 줄어드는 흐름이에요',
      '지방과 케톤체 활용이 중심이 될 수 있어요',
      '피로감이나 집중 변화가 나타날 수 있어요',
    ],
    referenceIds: ['metabolic-switch', 'if-nejm-review', 'starvation-fuel'],
  ),
  FastingStage(
    rangeLabel: '24~48시간',
    title: '공복 적응이 진행되는 구간',
    startMinutes: 24 * 60,
    endMinutes: 48 * 60,
    details: [
      '공복 상태에 대한 적응이 진행될 수 있어요',
      '케톤체 수치가 더 증가할 수 있어요',
      '무리하지 않고 컨디션을 살펴보는 것이 중요해요',
    ],
    referenceIds: [
      'if-nejm-review',
      'starvation-fuel',
      'thermogenesis-fasting',
    ],
  ),
  FastingStage(
    rangeLabel: '48시간 이상',
    title: '장시간 공복 구간',
    startMinutes: 48 * 60,
    details: [
      '장시간 공복 상태에 해당하는 구간이에요',
      '대사 변화가 크게 나타날 수 있어요',
      '불편함이 있다면 공복을 종료하는 것이 좋아요',
    ],
    referenceIds: [
      'adverse-events-adf',
      'thermogenesis-fasting',
      'if-nejm-review',
    ],
  ),
];
