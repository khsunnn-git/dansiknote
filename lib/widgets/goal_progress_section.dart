import 'package:flutter/material.dart';

import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';
import '../utils/app_formatters.dart';
import 'wellness_card.dart';

class GoalProgressSection extends StatelessWidget {
  const GoalProgressSection({
    super.key,
    required this.selectedGoalHours,
    required this.currentDuration,
    required this.onGoalSelected,
  });

  final int selectedGoalHours;
  final Duration currentDuration;
  final ValueChanged<int> onGoalSelected;

  @override
  Widget build(BuildContext context) {
    final progress = ((currentDuration.inMinutes) / (selectedGoalHours * 60))
        .clamp(0, 1)
        .toDouble();

    return WellnessCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('목표 진행도', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: FastingProvider.fastingGoals.map((goal) {
              return ChoiceChip(
                label: Text('${goal}h'),
                selected: selectedGoalHours == goal,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selectedGoalHours == goal
                      ? AppPalette.white
                      : AppPalette.textPrimary,
                ),
                selectedColor: AppPalette.accent,
                backgroundColor: AppPalette.surface,
                side: BorderSide.none,
                onSelected: (_) => onGoalSelected(goal),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                '${AppFormatters.formatDuration(currentDuration)} / $selectedGoalHours시간',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppPalette.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: AppPalette.accent,
              backgroundColor: AppPalette.surface,
            ),
          ),
        ],
      ),
    );
  }
}
