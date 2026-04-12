import 'package:flutter/material.dart';

import '../models/fasting_stage.dart';
import '../theme/app_palette.dart';

class FastingStageTimeline extends StatelessWidget {
  const FastingStageTimeline({super.key, required this.fastingDuration});

  final Duration fastingDuration;

  @override
  Widget build(BuildContext context) {
    final currentMinutes = fastingDuration.inMinutes;
    final activeIndex = fastingStages.indexWhere(
      (stage) => stage.containsMinutes(currentMinutes),
    );

    return SizedBox(
      height: 152,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 27),
        itemCount: fastingStages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final stage = fastingStages[index];
          final isActive = index == activeIndex;

          return _TimelineCard(stage: stage, isActive: isActive);
        },
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.stage, required this.isActive});

  final FastingStage stage;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 334,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isActive ? AppPalette.surface : AppPalette.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive
              ? AppPalette.accent.withValues(alpha: 0.18)
              : Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: AppPalette.shadow.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                stage.rangeLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppPalette.accent,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  stage.title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            stage.details.join('\n'),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              height: 1.5,
              color: AppPalette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
