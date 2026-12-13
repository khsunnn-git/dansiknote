import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';

import '../models/fasting_session.dart';
import '../models/weight_log.dart';
import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';
import '../utils/app_formatters.dart';
import '../widgets/fasting_end_time_dialog.dart';
import '../widgets/soft_gradient_background.dart';
import '../widgets/weight_input_dialog.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(_handleTabChange);
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();
    super.dispose();
  }

  void _handleTabChange() {
    if (mounted) {
      setState(() {});
    }
  }

  bool get _isWeightTab => _tabController.index == 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<FastingProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: provider.isInitialized
          ? SoftGradientBackground(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: _RecordHeader(
                                dateLabel: AppFormatters.formatDate(
                                  DateTime.now(),
                                ),
                              ),
                            ),
                          ),
                          if (_isWeightTab
                              ? provider.weightLogs.isNotEmpty
                              : provider.fastingHistory.isNotEmpty)
                            TextButton(
                              onPressed: () => _confirmClearAll(context),
                              style: TextButton.styleFrom(
                                foregroundColor: isDark
                                    ? AppPalette.darkTextSecondary
                                    : AppPalette.textSecondary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              child: const Text('전체 삭제'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _RecordTabs(
                        selectedIndex: _tabController.index,
                        onTap: (index) {
                          _tabController.animateTo(index);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _WeightLogTab(
                              weightLogs: provider.weightLogs,
                              onEdit: (log) =>
                                  _showWeightInputDialog(context, editing: log),
                              onDelete: (log) => _deleteWeight(context, log),
                            ),
                            _FastingHistoryTab(
                              sessions: provider.fastingHistory,
                              currentDuration: provider.fastingDuration,
                              hasActiveFast: provider.hasActiveFast,
                              lastMealTime: provider.lastMealTime,
                              fallbackGoalHours: provider.selectedGoalHours,
                              onEdit: (session) =>
                                  _editFastingEndTime(context, session),
                              onDelete: (session) =>
                                  _deleteFastingSession(context, session),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _isWeightTab
                            ? Center(
                                key: const ValueKey('weight-button'),
                                child: _RecordActionButton(
                                  label: '체중 입력',
                                  accentBackground: isDark,
                                  onPressed: () =>
                                      _showWeightInputDialog(context),
                                ),
                              )
                            : const SizedBox.shrink(
                                key: ValueKey('empty-button-space'),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _showWeightInputDialog(
    BuildContext context, {
    WeightLog? editing,
  }) async {
    final result = await showDialog<WeightInputResult>(
      context: context,
      builder: (_) => WeightInputDialog(
        initialWeight: editing?.weightKg,
        initialRecordedAt: editing?.recordedAt,
        title: editing == null ? '체중 입력' : '체중 수정',
        actionLabel: editing == null ? '저장' : '수정',
      ),
    );

    if (result == null || !context.mounted) {
      return;
    }

    if (editing == null) {
      await context.read<FastingProvider>().addWeight(
        result.weightKg,
        recordedAt: result.recordedAt,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('체중이 저장되었어요.')));
      }
      return;
    }

    await context.read<FastingProvider>().updateWeight(
      target: editing,
      weightKg: result.weightKg,
      recordedAt: result.recordedAt,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('체중이 수정되었어요.')));
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final isWeight = _isWeightTab;
    final kind = isWeight ? '체중' : '공복';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$kind 기록을 모두 삭제할까요?'),
        content: Text(
          isWeight
              ? '지금까지 입력한 체중 기록이 모두 지워지고 되돌릴 수 없어요.'
              : '끝난 공복 기록이 모두 지워지고 되돌릴 수 없어요. 진행 중인 공복은 그대로 남아요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppPalette.accent),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    final provider = context.read<FastingProvider>();
    if (isWeight) {
      await provider.clearWeightLogs();
    } else {
      await provider.clearFastingHistory();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$kind 기록을 모두 삭제했어요.')));
    }
  }

  Future<void> _deleteWeight(BuildContext context, WeightLog log) async {
    await context.read<FastingProvider>().deleteWeight(log);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('체중 기록을 삭제했어요.')));
    }
  }

  Future<void> _editFastingEndTime(
    BuildContext context,
    FastingSession session,
  ) async {
    final endedAt = await showDialog<DateTime>(
      context: context,
      builder: (_) => FastingEndTimeDialog(
        startedAt: session.startedAt,
        initialEndedAt: session.endedAt,
        title: '단식 종료 시간 수정',
        actionLabel: '수정',
        message: '단식을 끝낸 시간을 바꿀 수 있어요.',
      ),
    );
    if (endedAt == null || !context.mounted) {
      return;
    }

    await context.read<FastingProvider>().updateFastingSessionEnd(
      target: session,
      endedAt: endedAt,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('단식 종료 시간이 수정되었어요.')));
    }
  }

  Future<void> _deleteFastingSession(
    BuildContext context,
    FastingSession session,
  ) async {
    await context.read<FastingProvider>().deleteFastingSession(session);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('공복 기록을 삭제했어요.')));
    }
  }
}

class _RecordHeader extends StatelessWidget {
  const _RecordHeader({required this.dateLabel});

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
          '단식기록',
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

class _RecordTabs extends StatelessWidget {
  const _RecordTabs({required this.selectedIndex, required this.onTap});

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TabItem(
            label: '체중 로그',
            selected: selectedIndex == 0,
            onTap: () => onTap(0),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: _TabItem(
            label: '공복 로그',
            selected: selectedIndex == 1,
            onTap: () => onTap(1),
          ),
        ),
      ],
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = selected
        ? AppPalette.accent
        : isDark
        ? AppPalette.darkTextPrimary
        : AppPalette.textPrimary;

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 36,
        child: Column(
          children: [
            SizedBox(
              height: 24,
              child: Center(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: selected ? AppPalette.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightLogTab extends StatelessWidget {
  const _WeightLogTab({
    required this.weightLogs,
    required this.onEdit,
    required this.onDelete,
  });

  final List<WeightLog> weightLogs;
  final ValueChanged<WeightLog> onEdit;
  final ValueChanged<WeightLog> onDelete;

  @override
  Widget build(BuildContext context) {
    if (weightLogs.isEmpty) {
      return const _EmptyState(
        icon: _WeightEmptyIcon(),
        label: '아직 체중 기록이 없어요',
      );
    }

    final currentLog = weightLogs.first;
    final startLog = weightLogs.last;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _WeightSummaryCard(currentLog: currentLog, startLog: startLog),
        const SizedBox(height: 24),
        ...List.generate(weightLogs.length, (index) {
          final log = weightLogs[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == weightLogs.length - 1 ? 0 : 8,
            ),
            child: _WeightLogSlidableCard(
              log: log,
              onEdit: () => onEdit(log),
              onDelete: () => onDelete(log),
            ),
          );
        }),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.label});

  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w400,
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

class _WeightEmptyIcon extends StatelessWidget {
  const _WeightEmptyIcon();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark
        ? AppPalette.darkTextSecondary
        : AppPalette.textSecondary;

    return Icon(Icons.monitor_weight_outlined, size: 48, color: color);
  }
}

class _WeightSummaryCard extends StatelessWidget {
  const _WeightSummaryCard({required this.currentLog, required this.startLog});

  final WeightLog currentLog;
  final WeightLog startLog;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final difference = currentLog.weightKg - startLog.weightKg;
    final absDifference = difference.abs();
    final summaryLabel = switch (difference.compareTo(0)) {
      -1 => '-${AppFormatters.formatWeight(absDifference)}kg 감량',
      1 => '+${AppFormatters.formatWeight(absDifference)}kg 증가',
      _ => '0kg 변화 없음',
    };
    final summaryColor = difference < 0
        ? AppPalette.accentHighlight
        : difference > 0
        ? isDark
              ? AppPalette.darkTextPrimary
              : AppPalette.textPrimary
        : isDark
        ? AppPalette.darkTextSecondary
        : AppPalette.textSecondary;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                .withValues(alpha: isDark ? 0.45 : 0.25),
            blurRadius: isDark ? 22 : 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _WeightMetric(weight: startLog.weightKg, label: '시작 몸무게'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Icon(
                  Icons.keyboard_double_arrow_right_rounded,
                  size: 24,
                  color: AppPalette.accentHighlight,
                ),
              ),
              _WeightMetric(weight: currentLog.weightKg, label: '현재 몸무게'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            summaryLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: summaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightMetric extends StatelessWidget {
  const _WeightMetric({required this.weight, required this.label});

  final double weight;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: 90,
      child: Column(
        children: [
          Text(
            '${AppFormatters.formatWeight(weight)}kg',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDark
                  ? AppPalette.darkTextPrimary
                  : AppPalette.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              height: 1.5,
              color: isDark
                  ? AppPalette.darkTextSecondary
                  : AppPalette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightLogSlidableCard extends StatelessWidget {
  const _WeightLogSlidableCard({
    required this.log,
    required this.onEdit,
    required this.onDelete,
  });

  final WeightLog log;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                .withValues(alpha: isDark ? 0.42 : 0.14),
            blurRadius: isDark ? 22 : 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Slidable(
          key: ValueKey(log.recordedAt.toIso8601String()),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            extentRatio: 180 / 350,
            children: [
              CustomSlidableAction(
                onPressed: (_) => onEdit(),
                autoClose: true,
                backgroundColor: isDark
                    ? AppPalette.darkCardHighlight
                    : AppPalette.accentSurface,
                child: _WeightActionLabel(
                  label: '수정',
                  color: isDark
                      ? AppPalette.darkTextPrimary
                      : AppPalette.accent,
                ),
              ),
              CustomSlidableAction(
                onPressed: (_) => onDelete(),
                autoClose: true,
                backgroundColor: isDark
                    ? AppPalette.accent
                    : AppPalette.destructiveSurface,
                child: _WeightActionLabel(
                  label: '삭제',
                  color: isDark ? AppPalette.white : AppPalette.destructiveText,
                ),
              ),
            ],
          ),
          child: Container(
            color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppFormatters.formatDate(log.recordedAt),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppPalette.darkTextPrimary
                                  : AppPalette.textPrimary,
                            ),
                      ),
                      Text(
                        AppFormatters.formatTime(log.recordedAt),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${AppFormatters.formatWeight(log.weightKg)}kg',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppPalette.darkTextPrimary
                          : AppPalette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeightActionLabel extends StatelessWidget {
  const _WeightActionLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _FastingHistoryTab extends StatelessWidget {
  const _FastingHistoryTab({
    required this.sessions,
    required this.currentDuration,
    required this.hasActiveFast,
    required this.lastMealTime,
    required this.fallbackGoalHours,
    required this.onEdit,
    required this.onDelete,
  });

  final List<FastingSession> sessions;
  final Duration currentDuration;
  final bool hasActiveFast;
  final DateTime? lastMealTime;
  final int fallbackGoalHours;
  final ValueChanged<FastingSession> onEdit;
  final ValueChanged<FastingSession> onDelete;

  @override
  Widget build(BuildContext context) {
    if (!hasActiveFast && sessions.isEmpty) {
      return const _EmptyState(
        icon: _FastingEmptyIcon(),
        label: '아직 공복 기록이 없어요',
      );
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // 진행 중인 공복은 삭제할 수 없어요.
        if (hasActiveFast && lastMealTime != null)
          _HistoryCard(
            title: '${AppFormatters.formatDuration(currentDuration)} 진행중',
            subtitle:
                '시작 ${AppFormatters.formatMonthDayDot(lastMealTime!)} ${AppFormatters.formatTime(lastMealTime!)}',
            highlighted: true,
          ),
        if (hasActiveFast && sessions.isNotEmpty) const SizedBox(height: 8),
        ...sessions.asMap().entries.map((entry) {
          final isLast = entry.key == sessions.length - 1;
          final session = entry.value;
          final goalHours = session.effectiveGoalHours(fallbackGoalHours);
          final achieved = session.achievedGoal(fallbackGoalHours);
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
            child: _FastingSlidableCard(
              session: session,
              onEdit: () => onEdit(session),
              onDelete: () => onDelete(session),
              child: _HistoryCard(
                title: '${AppFormatters.formatDuration(session.duration)} 진행완료',
                subtitle:
                    '시작 ${AppFormatters.formatMonthDayDot(session.startedAt)} ${AppFormatters.formatTime(session.startedAt)}'
                    ' · 종료 ${AppFormatters.formatMonthDayDot(session.endedAt)} ${AppFormatters.formatTime(session.endedAt)}',
                badge: achieved ? '$goalHours시간 달성' : '목표 $goalHours시간',
                badgeHighlighted: achieved,
                withShadow: false,
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _FastingSlidableCard extends StatelessWidget {
  const _FastingSlidableCard({
    required this.session,
    required this.onEdit,
    required this.onDelete,
    required this.child,
  });

  final FastingSession session;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                .withValues(alpha: isDark ? 0.42 : 0.14),
            blurRadius: isDark ? 22 : 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Slidable(
          key: ValueKey(
            'fasting-${session.startedAt.toIso8601String()}-${session.endedAt.toIso8601String()}',
          ),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            extentRatio: 180 / 350,
            children: [
              CustomSlidableAction(
                onPressed: (_) => onEdit(),
                autoClose: true,
                backgroundColor: isDark
                    ? AppPalette.darkCardHighlight
                    : AppPalette.accentSurface,
                child: _WeightActionLabel(
                  label: '수정',
                  color: isDark
                      ? AppPalette.darkTextPrimary
                      : AppPalette.accent,
                ),
              ),
              CustomSlidableAction(
                onPressed: (_) => onDelete(),
                autoClose: true,
                backgroundColor: isDark
                    ? AppPalette.accent
                    : AppPalette.destructiveSurface,
                child: _WeightActionLabel(
                  label: '삭제',
                  color: isDark ? AppPalette.white : AppPalette.destructiveText,
                ),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _FastingEmptyIcon extends StatelessWidget {
  const _FastingEmptyIcon();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Icon(
              Icons.article_outlined,
              size: 40,
              color: isDark
                  ? AppPalette.darkTextSecondary
                  : AppPalette.textSecondary,
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Icon(
              Icons.close_rounded,
              size: 18,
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

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.title,
    required this.subtitle,
    this.highlighted = false,
    this.badge,
    this.badgeHighlighted = false,
    this.withShadow = true,
  });

  final String title;
  final String subtitle;
  final bool highlighted;
  final String? badge;
  final bool badgeHighlighted;
  final bool withShadow;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
        borderRadius: BorderRadius.circular(withShadow ? 16 : 0),
        boxShadow: withShadow
            ? [
                BoxShadow(
                  color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                      .withValues(alpha: isDark ? 0.42 : 0.14),
                  blurRadius: isDark ? 22 : 16,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: highlighted
                        ? AppPalette.accent
                        : isDark
                        ? AppPalette.darkTextPrimary
                        : AppPalette.textPrimary,
                  ),
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeHighlighted
                        ? (isDark
                              ? AppPalette.accent.withValues(alpha: 0.22)
                              : AppPalette.accentSurface)
                        : (isDark
                              ? AppPalette.darkCardHighlight
                              : AppPalette.surface),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: badgeHighlighted
                          ? AppPalette.accent
                          : isDark
                          ? AppPalette.darkTextSecondary
                          : AppPalette.textMuted,
                    ),
                  ),
                ),
            ],
          ),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
}

class _RecordActionButton extends StatelessWidget {
  const _RecordActionButton({
    required this.label,
    required this.onPressed,
    this.accentBackground = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool accentBackground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 191,
      height: 53,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: accentBackground
              ? AppPalette.accent
              : AppPalette.textPrimary,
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
