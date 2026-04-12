import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/fasting_stage.dart';
import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';
import '../utils/app_formatters.dart';
import '../widgets/app_bottom_sheet_container.dart';
import '../widgets/fasting_progress_circle.dart';
import '../widgets/soft_gradient_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FastingProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stage = fastingStages.firstWhere(
      (item) => item.containsMinutes(provider.fastingDuration.inMinutes),
      orElse: () => fastingStages.first,
    );
    final isActive = provider.hasActiveFast;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: provider.isInitialized
          ? SoftGradientBackground(
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: _HomeHeader(
                                dateLabel: AppFormatters.formatDate(
                                  DateTime.now(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                            Center(
                              child: _GoalTimeChip(
                                goalHours: provider.selectedGoalHours,
                                onTap: () => _showGoalPicker(context),
                              ),
                            ),
                            const SizedBox(height: 40),
                            Center(
                              child: FastingProgressCircle(
                                fastingDuration: provider.fastingDuration,
                                goalHours: provider.selectedGoalHours,
                                isActive: isActive,
                                title: isActive ? '현재 공복 시간' : '단식 시작 할까요?',
                              ),
                            ),
                            const SizedBox(height: 40),
                            Center(
                              child: _ActionButton(
                                label: isActive ? '단식 종료' : '단식 시작',
                                backgroundColor: isActive
                                    ? isDark
                                          ? AppPalette.darkButton
                                          : AppPalette.textPrimary
                                    : AppPalette.accent,
                                onPressed: () => _toggleFast(context),
                              ),
                            ),
                            if (isActive) ...[
                              const SizedBox(height: 40),
                              _NextMealSection(
                                stage: stage,
                                startTimeLabel:
                                    AppFormatters.formatRelativeMealTime(
                                      provider.lastMealTime,
                                      emptyText: '기록 없음',
                                    ),
                                nextMealLabel:
                                    AppFormatters.formatRelativeMealTime(
                                      provider.nextMealTime,
                                      emptyText: '--:--',
                                    ),
                                onEditStartTime: () =>
                                    _selectLastMealTime(context),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _toggleFast(BuildContext context) async {
    final provider = context.read<FastingProvider>();
    final wasActive = provider.hasActiveFast;

    if (wasActive) {
      await provider.finishFastNow();
    } else {
      await provider.startFastNow();
    }

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(wasActive ? '단식을 종료했어요.' : '단식을 시작했어요.')),
    );
  }

  Future<void> _showGoalPicker(BuildContext context) async {
    final provider = context.read<FastingProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      barrierColor: (isDark ? AppPalette.darkShadow : AppPalette.textPrimary)
          .withValues(alpha: 0.6),
      backgroundColor: Colors.transparent,
      builder: (context) {
        final sheetIsDark = Theme.of(context).brightness == Brightness.dark;

        return AppBottomSheetContainer(
          height: 390,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(36, 42, 36, 42),
            child: Column(
              children: FastingProvider.fastingGoals.map((goal) {
                final selected = goal == provider.selectedGoalHours;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      await provider.setGoalHours(goal);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: selected
                            ? sheetIsDark
                                  ? AppPalette.darkCardHighlight
                                  : AppPalette.accentSurface
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$goal시간',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? AppPalette.accent
                              : sheetIsDark
                              ? AppPalette.darkTextPrimary
                              : AppPalette.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectLastMealTime(BuildContext context) async {
    final provider = context.read<FastingProvider>();
    final now = DateTime.now();
    final initialDateTime = provider.lastMealTime ?? now;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDateTime.isAfter(now) ? now : initialDateTime,
      firstDate: DateTime(2020),
      lastDate: now,
      locale: const Locale('ko', 'KR'),
    );

    if (selectedDate == null || !context.mounted) {
      return;
    }

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDateTime),
    );

    if (selectedTime == null || !context.mounted) {
      return;
    }

    final selectedDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    if (selectedDateTime.isAfter(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('현재 시각보다 미래 시간은 선택할 수 없어요.')),
      );
      return;
    }

    await provider.updateLastMealTime(selectedDateTime);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('단식 시작 시간이 수정되었어요.')));
    }
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.dateLabel});

  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateLabel,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: isDark ? AppPalette.darkTextPrimary : AppPalette.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '단식노트',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: isDark ? AppPalette.darkTextPrimary : AppPalette.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _GoalTimeChip extends StatelessWidget {
  const _GoalTimeChip({required this.goalHours, required this.onTap});

  final int goalHours;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isDark ? AppPalette.darkSurface : AppPalette.surface,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                    .withValues(alpha: isDark ? 0.5 : 0.25),
                blurRadius: isDark ? 20 : 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '목표시간',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppPalette.darkTextSecondary
                      : AppPalette.textMuted,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '$goalHours시간',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark
                      ? AppPalette.darkTextPrimary
                      : AppPalette.textPrimary,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: isDark
                    ? AppPalette.darkTextPrimary
                    : AppPalette.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextMealSection extends StatelessWidget {
  const _NextMealSection({
    required this.stage,
    required this.startTimeLabel,
    required this.nextMealLabel,
    required this.onEditStartTime,
  });

  final FastingStage stage;
  final String startTimeLabel;
  final String nextMealLabel;
  final VoidCallback onEditStartTime;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Column(
            children: [
              _TimeInfoRow(
                label: '단식 시작',
                value: startTimeLabel,
                color: isDark
                    ? AppPalette.darkTextSecondary
                    : AppPalette.textSecondary,
                trailing: IconButton(
                  onPressed: onEditStartTime,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: isDark
                        ? AppPalette.darkTextSecondary
                        : AppPalette.textSecondary,
                  ),
                  tooltip: '시간 수정',
                ),
              ),
              const SizedBox(height: 10),
              _TimeInfoRow(
                label: '다음 식사 시간',
                value: nextMealLabel,
                color: AppPalette.accent,
                valueRightPadding: 20,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        _InfoCard(stage: stage),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.stage});

  final FastingStage stage;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                .withValues(alpha: isDark ? 0.45 : 0.08),
            blurRadius: isDark ? 22 : 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.accentSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _compactRangeLabel(stage.rangeLabel),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppPalette.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  stage.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppPalette.darkTextPrimary
                        : AppPalette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            stage.details.join(' '),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 14,
              height: 1.5,
              color: isDark
                  ? AppPalette.darkTextSecondary
                  : AppPalette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _compactRangeLabel(String label) {
    return label.replaceAll('시간 이상', '+h').replaceAll('시간', 'h');
  }
}

class _TimeInfoRow extends StatelessWidget {
  const _TimeInfoRow({
    required this.label,
    required this.value,
    required this.color,
    this.trailing,
    this.valueRightPadding = 0,
  });

  final String label;
  final String value;
  final Color color;
  final Widget? trailing;
  final double valueRightPadding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w400,
            color: isDark
                ? AppPalette.darkTextSecondary
                : AppPalette.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: valueRightPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 14,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 20,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: trailing!,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.backgroundColor,
    required this.onPressed,
  });

  final String label;
  final Color backgroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 191,
      height: 53,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: AppPalette.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          elevation: Theme.of(context).brightness == Brightness.dark ? 8 : 0,
          shadowColor: Theme.of(context).brightness == Brightness.dark
              ? AppPalette.darkShadow.withValues(alpha: 0.45)
              : AppPalette.shadow.withValues(alpha: 0.2),
        ),
        child: Text(label),
      ),
    );
  }
}
