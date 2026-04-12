import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import 'wellness_card.dart';

class GuidanceCard extends StatelessWidget {
  const GuidanceCard({super.key, required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final guidance = _guidanceFor(duration);

    return WellnessCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('현재 가이드', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          Text(
            guidance.title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppPalette.accent),
          ),
          const SizedBox(height: 12),
          ...guidance.lines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(line, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ],
      ),
    );
  }

  _GuidanceContent _guidanceFor(Duration duration) {
    final hours = duration.inHours;

    if (hours < 4) {
      return const _GuidanceContent(
        title: '식후 상태',
        lines: ['음식 소화·흡수 진행', '포만감 / 나른함 가능'],
      );
    }

    if (hours < 8) {
      return const _GuidanceContent(
        title: '혈당 안정화 구간',
        lines: ['슬슬 허기질 수 있어요'],
      );
    }

    if (hours < 12) {
      return const _GuidanceContent(
        title: '지방 사용 비중 증가 시작',
        lines: ['허기가 파도처럼 올 수 있어요'],
      );
    }

    if (hours < 16) {
      return const _GuidanceContent(
        title: '저장 에너지 사용 진행',
        lines: ['가볍게 느끼는 사람도 있어요'],
      );
    }

    if (hours < 24) {
      return const _GuidanceContent(
        title: '지방 연료 활용 증가 경향',
        lines: ['컨디션 체크하세요'],
      );
    }

    return const _GuidanceContent(title: '무리하지 마세요', lines: ['개인차가 큽니다']);
  }
}

class _GuidanceContent {
  const _GuidanceContent({required this.title, required this.lines});

  final String title;
  final List<String> lines;
}
