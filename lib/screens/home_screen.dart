import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/fasting_session.dart';
import '../models/fasting_stage.dart';
import '../models/fasting_stats.dart';
import '../providers/fasting_provider.dart';
import '../screens/fasting_stage_detail_screen.dart';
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
    final stats = provider.stats;
    final stageIndex = fastingStages.indexOf(stage);
    final nextStage = stageIndex >= 0 && stageIndex < fastingStages.length - 1
        ? fastingStages[stageIndex + 1]
        : null;
    final untilNextStage = nextStage == null
        ? null
        : Duration(minutes: nextStage.startMinutes) - provider.fastingDuration;
    final reachedGoal = provider.goalRatio >= 1;
    final percent = (provider.goalRatio * 100).floor();
    final statusLabel = !isActive
        ? null
        : reachedGoal
        ? '목표 달성 · +${_compactDuration(provider.overGoalDuration)}'
        : '$percent% · ${_compactDuration(provider.remainingToGoal)} 남음';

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
                                statusLabel: statusLabel,
                                statusHighlighted: reachedGoal,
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
                            if (stats.totalCompleted > 0 || isActive) ...[
                              const SizedBox(height: 32),
                              _StreakSummaryCard(
                                stats: stats,
                                fallbackGoalHours: provider.selectedGoalHours,
                              ),
                            ],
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
                                nextStage: nextStage,
                                untilNextStage: untilNextStage,
                                onEditStartTime: () =>
                                    _selectLastMealTime(context),
                                onViewDetails: () =>
                                    _showFastingStageDetails(context),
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

  Future<void> _showFastingStageDetails(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const FastingStageDetailScreen()),
    );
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
    required this.nextStage,
    required this.untilNextStage,
    required this.onEditStartTime,
    required this.onViewDetails,
  });

  final FastingStage stage;
  final String startTimeLabel;
  final String nextMealLabel;
  final FastingStage? nextStage;
  final Duration? untilNextStage;
  final VoidCallback onEditStartTime;
  final VoidCallback onViewDetails;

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
              if (nextStage != null && untilNextStage != null) ...[
                const SizedBox(height: 10),
                _TimeInfoRow(
                  label: '다음 단계',
                  value:
                      '${nextStage!.startMinutes ~/ 60}시간 구간까지 ${_compactDuration(untilNextStage!)}',
                  color: isDark
                      ? AppPalette.darkTextPrimary
                      : AppPalette.textPrimary,
                  valueRightPadding: 20,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        _InfoCard(stage: stage, onTap: onViewDetails),
        const SizedBox(height: 18),
        const _ReferencesSection(),
      ],
    );
  }
}

String _compactDuration(Duration duration) {
  final totalMinutes = duration.inMinutes < 0 ? 0 : duration.inMinutes;
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) {
    return '$minutes분';
  }
  if (minutes == 0) {
    return '$hours시간';
  }
  return '$hours시간 $minutes분';
}

class _StreakSummaryCard extends StatelessWidget {
  const _StreakSummaryCard({
    required this.stats,
    required this.fallbackGoalHours,
  });

  final FastingStats stats;
  final int fallbackGoalHours;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final FastingSession? last = stats.lastSession;
    final lastAchieved = last?.achievedGoal(fallbackGoalHours) ?? false;
    final week = stats.lastDays(7);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                .withValues(alpha: isDark ? 0.45 : 0.12),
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
              const Icon(
                Icons.local_fire_department_rounded,
                size: 22,
                color: AppPalette.accent,
              ),
              const SizedBox(width: 6),
              Text(
                stats.currentStreak > 0
                    ? '${stats.currentStreak}일 연속 목표 달성'
                    : '오늘부터 연속 기록을 시작해요',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppPalette.darkTextPrimary
                      : AppPalette.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '최장 ${stats.longestStreak}일',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: isDark
                      ? AppPalette.darkTextSecondary
                      : AppPalette.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: week.map((day) {
              final isToday = day.day == dateOnly(stats.now);
              return Column(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: day.achieved
                          ? AppPalette.accent
                          : day.hasRecord
                          ? AppPalette.accentSurface
                          : (isDark
                                ? AppPalette.darkCardHighlight
                                : AppPalette.surface),
                      border: isToday
                          ? Border.all(color: AppPalette.accent, width: 1.5)
                          : day.hasRecord && !day.achieved
                          ? Border.all(
                              color: AppPalette.accentRing.withValues(
                                alpha: 0.6,
                              ),
                            )
                          : null,
                    ),
                    child: day.achieved
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: AppPalette.white,
                          )
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isToday ? '오늘' : _weekdayLabel(day.day),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      color: isToday
                          ? AppPalette.accent
                          : isDark
                          ? AppPalette.darkTextSecondary
                          : AppPalette.textMuted,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
          if (last != null) ...[
            const SizedBox(height: 14),
            Divider(
              height: 1,
              color: isDark
                  ? AppPalette.darkBorder
                  : AppPalette.surfaceMuted.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '지난 단식',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: isDark
                        ? AppPalette.darkTextSecondary
                        : AppPalette.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  AppFormatters.formatDuration(last.duration),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppPalette.darkTextPrimary
                        : AppPalette.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  lastAchieved
                      ? '목표 ${last.effectiveGoalHours(fallbackGoalHours)}시간 달성'
                      : '목표까지 ${_compactDuration(Duration(hours: last.effectiveGoalHours(fallbackGoalHours)) - last.duration)} 부족',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: lastAchieved
                        ? AppPalette.accent
                        : isDark
                        ? AppPalette.darkTextSecondary
                        : AppPalette.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _weekdayLabel(DateTime day) =>
      const ['월', '화', '수', '목', '금', '토', '일'][day.weekday - 1];
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.stage, this.onTap});

  final FastingStage stage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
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
        ),
      ),
    );
  }

  String _compactRangeLabel(String label) {
    return label.replaceAll('시간 이상', 'h~').replaceAll('시간', 'h');
  }
}

class _ReferencesSection extends StatelessWidget {
  const _ReferencesSection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final references = healthReferencesForIds(featuredHealthReferenceIds);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppPalette.darkBorder
                : AppPalette.surfaceMuted.withValues(alpha: 0.8),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '출처 및 안내',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppPalette.darkTextPrimary
                  : AppPalette.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...references.map(
            (reference) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReferenceLink(reference: reference),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '카드 내용은 일반적인 건강 정보를 쉽게 풀어쓴 참고용 안내입니다.\n개인차가 크며, 증상이 있거나 기저질환·복용약이 있다면 의료진과 상담하세요.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w300,
              color: isDark
                  ? AppPalette.darkTextSecondary
                  : AppPalette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceLink extends StatelessWidget {
  const _ReferenceLink({required this.reference});

  final HealthReference reference;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openReference(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: AppPalette.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reference.title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppPalette.darkTextSecondary
                            : AppPalette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reference.citation,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w300,
                        color: isDark
                            ? AppPalette.darkTextMuted
                            : AppPalette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openReference(BuildContext context) async {
    final uri = Uri.parse(reference.url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('출처 링크를 열 수 없어요.')));
    }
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
