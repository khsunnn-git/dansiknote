// 건강하게 먹기 가이드 데이터.
//
// 특정 다이어트 규칙을 그대로 따르기보다, 단백질과 채소를 충분히 먹고
// 정제 탄수화물·당을 줄이는 일반적인 건강식 원칙을 정리했다.
// 저탄수·고단백 구성은 스위치온 다이어트(박용우)의 원칙을 일부 참고했다.

class FoodGroup {
  const FoodGroup({
    required this.name,
    required this.hint,
    required this.items,
  });

  final String name;
  final String hint;
  final List<String> items;
}

class ShakeRecipe {
  const ShakeRecipe({
    required this.name,
    required this.ingredients,
    required this.tip,
  });

  final String name;
  final List<String> ingredients;
  final String tip;
}

class MealRecipe {
  const MealRecipe({
    required this.name,
    required this.videoId,
    required this.tag,
    required this.ingredients,
    required this.steps,
  });

  final String name;

  /// 원본 레시피 영상(유튜브) id. 출처 표시용이에요.
  final String videoId;

  /// 언제 먹기 좋은지, 예: '1주차부터'.
  final String tag;
  final List<String> ingredients;
  final List<String> steps;

  String get photoUrl => youtubeThumbnail(videoId);
  String get largePhotoUrl => youtubeLargeThumbnail(videoId);
  String get videoUrl => youtubeUrl(videoId);
}

class YoutubeRecipe {
  const YoutubeRecipe({
    required this.title,
    required this.channel,
    required this.views,
    required this.videoId,
  });

  final String title;
  final String channel;

  /// 2026년 12월 기준 조회수.
  final String views;
  final String videoId;

  String get thumbnailUrl => youtubeThumbnail(videoId);
  String get videoUrl => youtubeUrl(videoId);
}

/// 16:9 썸네일(위아래 검은 띠 없음).
String youtubeThumbnail(String videoId) =>
    'https://i.ytimg.com/vi/$videoId/mqdefault.jpg';

/// 큰 화면용 고해상도 16:9 썸네일. 없는 영상도 있어서 실패하면 [youtubeThumbnail]을 써요.
String youtubeLargeThumbnail(String videoId) =>
    'https://i.ytimg.com/vi/$videoId/hq720.jpg';

String youtubeUrl(String videoId) => 'https://www.youtube.com/watch?v=$videoId';

class ExerciseMove {
  const ExerciseMove({
    required this.name,
    required this.dose,
    required this.how,
    this.easier,
  });

  final String name;
  final String dose;
  final String how;
  final String? easier;
}

class ExerciseLevel {
  const ExerciseLevel({
    required this.title,
    required this.walking,
    required this.strength,
  });

  final String title;
  final String walking;
  final String strength;
}

class GuideTip {
  const GuideTip(this.title, this.body);

  final String title;
  final String body;
}

class GuideSource {
  const GuideSource(this.label, this.url);

  final String label;
  final String url;
}

abstract final class HealthyEatingGuide {
  static const plateRules = [
    GuideTip('접시 절반은 채소', '잎채소, 브로콜리, 버섯처럼 색깔 있는 채소를 먼저 채워요.'),
    GuideTip('손바닥만큼 단백질', '두부, 달걀, 닭가슴살, 생선을 끼니마다 챙겨요.'),
    GuideTip('밥은 주먹 반~한 개', '흰쌀보다 현미·잡곡, 고구마, 단호박이 좋아요.'),
    GuideTip('물 하루 1.5~2L', '배고픔이 갈증일 때도 많아요. 단 음료 대신 물이나 차를 마셔요.'),
  ];

  static const dailyHabits = [
    '채소나 단백질부터 먼저 먹고, 밥은 마지막에 먹어요.',
    '공복 기록과 함께 저녁은 잠들기 3~4시간 전에 마쳐요.',
    '완벽하게 하기보다 일주일에 대부분 지키는 걸 목표로 해요.',
  ];

  static const goodFoods = [
    FoodGroup(
      name: '단백질',
      hint: '끼니마다 손바닥 하나',
      items: ['두부·연두부', '달걀', '닭가슴살', '생선·연어', '새우·오징어', '콩·병아리콩', '무가당 그릭요거트'],
    ),
    FoodGroup(
      name: '채소',
      hint: '접시 절반',
      items: ['양배추', '브로콜리', '시금치', '오이', '버섯', '파프리카', '쌈채소', '토마토', '미역·김'],
    ),
    FoodGroup(
      name: '좋은 탄수화물',
      hint: '주먹 반~한 개',
      items: ['현미·잡곡밥', '고구마', '단호박', '귀리', '통곡물빵'],
    ),
    FoodGroup(
      name: '과일',
      hint: '하루 1~2개',
      items: ['베리류', '사과', '귤', '키위', '바나나(운동 전후)'],
    ),
    FoodGroup(
      name: '좋은 지방',
      hint: '조금씩',
      items: ['올리브유', '들기름', '아보카도', '견과류 한 줌'],
    ),
  ];

  static const reduceFoods = [
    '설탕·시럽',
    '과자·디저트',
    '빵·떡',
    '라면·면',
    '흰쌀밥 많이',
    '과일주스·탄산음료',
    '술',
    '튀김',
    '가공육(햄·소시지)',
  ];

  static const cookingTips = [
    '굽기, 찌기, 데치기, 에어프라이어를 써요. 튀김은 가끔만요.',
    '양념은 소금, 후추, 간장 약간, 들기름·올리브유로 간단하게 해요.',
    '시판 소스(케첩·마요네즈·드레싱)는 적게, 레몬즙이나 식초로 대신해요.',
  ];

  static const shakeIntro =
      '바쁜 아침이나 간식 대신 한 잔이면 단백질을 쉽게 채울 수 있어요. 끼니를 모두 쉐이크로 바꿀 필요는 없어요.';

  static const shakeChecklist = [
    '당류 0~2g 이하인 제품',
    '1회분 단백질 20g 이상',
    '원재료가 단순한 제품(감미료·첨가물 적은 것)',
    '유당이 불편하면 분리유청(WPI)이나 식물성(대두·완두) 단백질',
  ];

  static const shakes = [
    ShakeRecipe(
      name: '기본 쉐이크',
      ingredients: ['무가당 단백질 파우더 1회분', '물 또는 무가당 두유 250ml'],
      tip: '가장 간단해요. 차갑게 마시면 포만감이 좋아요.',
    ),
    ShakeRecipe(
      name: '그린 쉐이크',
      ingredients: ['단백질 파우더 1회분', '무가당 두유 200ml', '시금치 한 줌', '올리브유 1작은술'],
      tip: '채소까지 한 번에 챙길 수 있어요.',
    ),
    ShakeRecipe(
      name: '요거트 쉐이크',
      ingredients: ['단백질 파우더 1회분', '무가당 요거트 100g', '물 150ml'],
      tip: '걸쭉해서 아침 대용으로 든든해요.',
    ),
  ];

  static const parkChannelUrl = 'https://www.youtube.com/@dr_ywoo';

  /// 박용우 박사 공식 유튜브(의사 박용우)의 '박용우네 레시피'에서 고른 메뉴예요.
  /// 재료와 순서는 영상 고정 댓글·설명을 바탕으로 짧게 정리했어요.
  static const recipes = [
    MealRecipe(
      name: '두부 샐러드',
      videoId: 'MsJp0iXpdxg',
      tag: '1주차부터',
      ingredients: [
        '두부 125g',
        '샐러드 채소',
        '양파 1/4개',
        '브로콜리 한 줌',
        '파프리카',
        '레몬 1/2개',
        '올리브유, 저염 소금, 후추',
      ],
      steps: [
        '레몬즙, 저염 소금 조금, 올리브유를 섞어 드레싱을 만들어요.',
        '채소를 썰어 그릇에 담고 드레싱에 버무려요.',
        '두부를 먹기 좋게 잘라 올리고 후추와 올리브유를 살짝 뿌려요.',
      ],
    ),
    MealRecipe(
      name: '들기름 두부면 샐러드',
      videoId: 'MsJp0iXpdxg',
      tag: '1주차부터',
      ingredients: [
        '두부면 100g',
        '가지, 느타리버섯',
        '양파 1/4개, 부추 한 줌',
        '오이 1/3개, 파프리카',
        '깻잎 3장',
        '들기름, 진간장, 후추, 깨',
      ],
      steps: [
        '가지와 버섯을 들기름에 간장 조금 넣고 숨이 죽을 만큼만 볶아요.',
        '양파, 부추, 오이, 파프리카, 깻잎을 채 썰어 두부면과 함께 담아요.',
        '볶은 가지와 버섯을 올리고 간장 1큰술, 들기름을 넣어 버무려요.',
        '깻잎, 깨, 후추를 올려 마무리해요.',
      ],
    ),
    MealRecipe(
      name: '두부 스테이크',
      videoId: 'citGTe35oqE',
      tag: '1주차부터',
      ingredients: [
        '두부 1모',
        '양파, 당근, 애호박, 파프리카',
        '표고·느타리버섯, 숙주',
        '다진 마늘 1큰술',
        '진간장 1큰술, 액젓 1큰술',
        '아보카도유, 참기름, 후추',
      ],
      steps: [
        '두부를 가로로 썰어 기름 두른 팬에 노릇하게 구워 덜어 둬요.',
        '채소는 모두 채 썰어요.',
        '같은 팬에 다진 마늘을 먼저 볶고 채소를 넣어 볶아요.',
        '간장, 액젓, 후추로 간하고 참기름을 둘러요.',
        '구운 두부 위에 볶은 채소를 듬뿍 올려요.',
      ],
    ),
    MealRecipe(
      name: '두부 고기 쌈밥',
      videoId: 'kP6scDTA5g8',
      tag: '박용우네 한끼',
      ingredients: [
        '밥 1공기',
        '두부 1/4모',
        '차돌박이나 삼겹살',
        '상추, 깻잎',
        '저당 쌈장 1큰술',
        '다진 마늘 1큰술, 들기름 1큰술',
        '청양고추, 깨, 후추',
      ],
      steps: [
        '고기는 끓는 물에 데쳐 후추를 뿌려 둬요.',
        '밥에 물기를 짠 두부, 쌈장, 마늘, 들기름, 깨를 넣고 비벼요.',
        '상추에 깻잎을 겹치고 고기를 올려 동그랗게 말아요.',
        '그 위에 비빈 밥을 올리고 청양고추를 얹어요.',
      ],
    ),
    MealRecipe(
      name: '참치 낫토 비빔밥',
      videoId: '81uMWfe_F24',
      tag: '박용우네 한끼',
      ingredients: [
        '보리밥',
        '참치 작은 캔 1개',
        '낫토 1팩',
        '달걀 2개',
        '깻잎 6장, 양파 1/4개',
        '씻은 신김치, 김가루, 청양고추',
        '간장 1큰술, 참기름, 깨, 후추',
      ],
      steps: [
        '참치는 기름을 꼭 짜 둬요.',
        '그릇에 보리밥을 담고 채 썬 깻잎과 깍둑 썬 양파를 올려요.',
        '참치, 잘 저은 낫토, 스크램블한 달걀, 다진 김치를 올려요.',
        '김가루, 청양고추, 간장, 후추, 깨, 참기름을 넣어 비벼 먹어요.',
      ],
    ),
    MealRecipe(
      name: '밥 오믈렛',
      videoId: 'z8Z6JnLgnho',
      tag: '4일차부터',
      ingredients: [
        '달걀',
        '밥 2숟가락',
        '파, 양파',
        '버섯, 당근, 애호박 (있으면)',
        '간장 조금, 맛술, 소금',
        '식용유, 참기름',
      ],
      steps: [
        '채소를 잘게 썰어 소금을 살짝 넣고 볶아요.',
        '달걀을 풀고 간장을 조금 넣어요.',
        '달걀물에 볶은 채소와 밥을 섞어요.',
        '기름 두른 팬에 부쳐 원하는 토핑을 올려요.',
      ],
    ),
  ];

  /// 유튜브에서 조회수가 높은 다이어트 레시피 영상이에요. 누르면 유튜브로 넘어가요.
  static const youtubeRecipes = [
    YoutubeRecipe(
      title: '양배추와 두부를 이렇게 먹으면 살도 안 찌고 맛있어요',
      channel: '무니키친',
      views: '1680만',
      videoId: 'NP5vh3RZlIM',
    ),
    YoutubeRecipe(
      title: '두부와 참치로 만드는 속 편한 요리',
      channel: '수리키친',
      views: '775만',
      videoId: 'GfJy8Xcb5kQ',
    ),
    YoutubeRecipe(
      title: '식빵 없이 두부가 통으로 들어간 두부 토스트',
      channel: '메리니즈부엌',
      views: '685만',
      videoId: '5ipglercG6k',
    ),
    YoutubeRecipe(
      title: '양배추와 계란으로 간단한 한 끼',
      channel: '수리키친',
      views: '529만',
      videoId: 'pG9yMDC2hK4',
    ),
    YoutubeRecipe(
      title: '25kg 감량하면서 먹은 한 그릇 식단 10가지',
      channel: '무니키친',
      views: '374만',
      videoId: 'HeUBLYRbhw0',
    ),
    YoutubeRecipe(
      title: '5분 완성 순두부 계란탕',
      channel: '딸을 위한 레시피',
      views: '352만',
      videoId: 'SgbK5INDgA8',
    ),
    YoutubeRecipe(
      title: '다이어트 식단을 g 단위로 뜯어보기',
      channel: '핏블리',
      views: '334만',
      videoId: 'qcTxaFMWzKs',
    ),
    YoutubeRecipe(
      title: '양배추 오믈렛 (오코노미야키 스타일)',
      channel: '모두의주방',
      views: '324만',
      videoId: '43wvC7Cg0rs',
    ),
    YoutubeRecipe(
      title: '샌드위치 가게보다 맛있는 다이어트 샌드위치',
      channel: '샌드위치는 핑계고',
      views: '299만',
      videoId: 'VnSendYMoqE',
    ),
    YoutubeRecipe(
      title: '하루 종일 배부른 고단백 식단 7가지',
      channel: '건강한서룩',
      views: '51만',
      videoId: 'mwQps8WWNVE',
    ),
  ];

  static const resetSteps = [
    GuideTip(
      '자책하지 말고 기록만 해요',
      '한 끼로 흐름이 무너지지 않아요. 무엇을 먹었는지만 적고 다음 끼니부터 다시 시작해요.',
    ),
    GuideTip(
      '다음 끼니는 단백질 + 채소',
      '단백질 쉐이크 한 잔, 또는 두부·달걀·닭가슴살에 채소를 듬뿍 곁들여요. 밥은 이 끼니엔 조금만요.',
    ),
    GuideTip('물을 넉넉히 마셔요', '짜거나 단 음식을 먹었다면 물을 평소보다 2~3잔 더 마셔요. 허브티도 괜찮아요.'),
    GuideTip('식후 10~15분 가볍게 걸어요', '먹은 뒤 바로 앉아 있지 말고 천천히 걸으면 혈당이 덜 출렁여요.'),
    GuideTip(
      '오늘 밤은 평소대로 공복',
      '저녁을 일찍 마치고 평소 공복 시간을 지켜요. 많이 먹은 만큼 하루 종일 굶어서 채우려 하지는 않아요.',
    ),
    GuideTip('내일은 평소 식단 그대로', '양을 확 줄이거나 굶지 말고, 평소처럼 단백질과 채소 위주로 먹어요.'),
  ];

  static const resetMeals = [
    (when: '다음 끼니', menu: '기본 쉐이크 또는 두부 달걀 스크램블'),
    (when: '그 다음 끼니', menu: '생선구이 쌈 정식, 연두부 미역국'),
    (when: '간식이 당기면', menu: '오이·파프리카 스틱, 무가당 요거트'),
  ];

  static const exerciseIntro =
      '근육이 적은 몸은 굶기만 하면 근육부터 빠지기 쉬워요. 걷기로 지방을 태우고, 맨몸 근력운동으로 근육을 지키면서 천천히 빼요.';

  static const exerciseLevels = [
    ExerciseLevel(
      title: '처음 2주',
      walking: '하루 20~30분, 식후 10분 걷기',
      strength: '주 2회, 아래 동작 각 1~2세트',
    ),
    ExerciseLevel(
      title: '익숙해지면',
      walking: '하루 40~60분 또는 7~8천 보',
      strength: '주 3회, 각 2~3세트',
    ),
  ];

  static const exerciseMoves = [
    ExerciseMove(
      name: '의자 스쿼트',
      dose: '10회',
      how: '의자 앞에 서서 엉덩이가 의자에 닿을 듯 앉았다 일어나요.',
      easier: '힘들면 의자에 완전히 앉았다 일어나요.',
    ),
    ExerciseMove(
      name: '벽 푸시업',
      dose: '10회',
      how: '벽에 손을 짚고 가슴이 벽에 가까워지게 팔을 굽혔다 펴요.',
      easier: '벽에 더 가까이 서면 쉬워져요.',
    ),
    ExerciseMove(
      name: '글루트 브릿지',
      dose: '12회',
      how: '누워서 무릎을 세우고 엉덩이를 들어 1초 버텼다 내려요.',
    ),
    ExerciseMove(
      name: '까치발 들기',
      dose: '15회',
      how: '벽이나 의자를 잡고 발뒤꿈치를 천천히 들었다 내려요.',
    ),
    ExerciseMove(
      name: '버드독',
      dose: '좌우 8회',
      how: '네발 자세에서 반대쪽 팔과 다리를 뻗어 2초 버텨요.',
      easier: '팔이나 다리 하나씩만 뻗어도 돼요.',
    ),
  ];

  static const exerciseCautions = [
    '근력운동한 날은 단백질을 평소보다 조금 더 챙겨요.',
    '어지럽거나 손이 떨리면 바로 멈추고 쉬어요.',
    '긴 공복 중에는 강한 운동을 피하고 걷기만 해요.',
    '다음 날 근육통이 심하면 하루 쉬어요.',
  ];

  static const disclaimer =
      '일반적인 건강식 원칙을 정리한 참고용 안내이며 의학적 조언이 아니에요. '
      '당뇨·고혈압 등으로 약을 먹고 있거나, 임신·수유 중이거나, 섭식 문제가 있었다면 식단을 크게 바꾸기 전에 의사와 상의하세요.';

  static const sources = [
    GuideSource(
      '저탄수·고단백 구성은 스위치온 다이어트(박용우) 원칙을 일부 참고했어요',
      'https://www.newsis.com/view/NISX20241108_0002952082',
    ),
    GuideSource(
      '박용우 레시피는 공식 유튜브 「의사 박용우」의 박용우네 레시피를 정리했어요',
      'https://www.youtube.com/playlist?list=PL7nDZZOt5LpUJ9FrCZrVlnpdZGsep53Ae',
    ),
  ];
}
