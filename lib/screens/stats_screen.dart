import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/fasting_stats.dart';
import '../models/weight_log.dart';
import '../providers/fasting_provider.dart';
import '../theme/app_palette.dart';
import '../utils/app_formatters.dart';
import '../widgets/soft_gradient_background.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FastingProvider>();

    if (!provider.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final stats = provider.stats;
    final rate = stats.achievementRateLast7Days;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftGradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 120),
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: _StatsHeader(),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: '7일 평균 공복',
                      value: stats.averageLast7Days == null
                          ? '--'
                          : _hoursMinutes(stats.averageLast7Days!),
                      caption: '최근 ${stats.sessionCountLast7Days}회 기준',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: '목표 달성률',
                      value: rate == null ? '--' : '${(rate * 100).round()}%',
                      caption: '최근 7일',
                      highlighted: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: '현재 연속',
                      value: '${stats.currentStreak}일',
                      caption: '목표 달성 기준',
                      icon: Icons.local_fire_department_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: '최장 연속',
                      value: '${stats.longestStreak}일',
                      caption: '총 ${stats.totalCompleted}회 단식',
                      icon: Icons.emoji_events_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: '최근 7일 공복 시간',
                trailing: '목표 ${provider.selectedGoalHours}시간',
                child: SizedBox(
                  height: 180,
                  child: _WeeklyBarChart(
                    days: stats.lastDays(7),
                    goalHours: provider.selectedGoalHours,
                    today: dateOnly(stats.now),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: '월간 달성 캘린더',
                child: _MonthlyCalendar(stats: stats),
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: '체중 변화',
                child: _WeightTrend(logs: provider.weightLogs),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _hoursMinutes(Duration duration) {
  final hours = duration.inMinutes ~/ 60;
  final minutes = duration.inMinutes % 60;
  return minutes == 0 ? '$hours시간' : '$hours시간 $minutes분';
}

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color _primaryText(BuildContext context) =>
    _isDark(context) ? AppPalette.darkTextPrimary : AppPalette.textPrimary;

Color _secondaryText(BuildContext context) =>
    _isDark(context) ? AppPalette.darkTextSecondary : AppPalette.textSecondary;

BoxDecoration _cardDecoration(BuildContext context) {
  final isDark = _isDark(context);
  return BoxDecoration(
    color: isDark ? AppPalette.darkCardBackground : AppPalette.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: (isDark ? AppPalette.darkShadow : AppPalette.shadow).withValues(
          alpha: isDark ? 0.45 : 0.12,
        ),
        blurRadius: isDark ? 22 : 16,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

class _StatsHeader extends StatelessWidget {
  const _StatsHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppFormatters.formatDate(DateTime.now()),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: _primaryText(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '통계',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: _primaryText(context),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.caption,
    this.highlighted = false,
    this.icon,
  });

  final String label;
  final String value;
  final String caption;
  final bool highlighted;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: AppPalette.accent),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: _secondaryText(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: highlighted ? AppPalette.accent : _primaryText(context),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: _isDark(context)
                  ? AppPalette.darkTextMuted
                  : AppPalette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.trailing});

  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _primaryText(context),
                ),
              ),
              const Spacer(),
              if (trailing != null)
                Text(
                  trailing!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.accent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  const _WeeklyBarChart({
    required this.days,
    required this.goalHours,
    required this.today,
  });

  final List<DailyFasting> days;
  final int goalHours;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final maxHours = math.max(
      goalHours * 1.25,
      days
          .map((day) => day.longest.inMinutes / 60)
          .fold<double>(0, (a, b) => math.max(a, b)),
    );

    return Column(
      children: [
        Expanded(
          child: CustomPaint(
            size: Size.infinite,
            painter: _BarChartPainter(
              values: days.map((day) => day.longest.inMinutes / 60).toList(),
              achieved: days.map((day) => day.achieved).toList(),
              goalHours: goalHours.toDouble(),
              maxHours: maxHours,
              isDark: _isDark(context),
              labelStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _secondaryText(context),
              ),
              goalLabelStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppPalette.accent,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: days.map((day) {
            final isToday = day.day == today;
            return Expanded(
              child: Text(
                isToday ? '오늘' : AppFormatters.formatShortDate(day.day),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                  color: isToday ? AppPalette.accent : _secondaryText(context),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.values,
    required this.achieved,
    required this.goalHours,
    required this.maxHours,
    required this.isDark,
    required this.labelStyle,
    required this.goalLabelStyle,
  });

  final List<double> values;
  final List<bool> achieved;
  final double goalHours;
  final double maxHours;
  final bool isDark;
  final TextStyle labelStyle;
  final TextStyle goalLabelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const topPadding = 18.0;
    final chartHeight = size.height - topPadding;
    final slot = size.width / values.length;
    final barWidth = math.min(22.0, slot * 0.5);

    double yFor(double hours) =>
        topPadding + chartHeight * (1 - (hours / maxHours).clamp(0.0, 1.0));

    // 바닥선
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()
        ..color = isDark ? AppPalette.darkBorder : AppPalette.surfaceMuted
        ..strokeWidth = 1,
    );

    for (var i = 0; i < values.length; i++) {
      final hours = values[i];
      final centerX = slot * i + slot / 2;
      if (hours <= 0) {
        canvas.drawCircle(
          Offset(centerX, size.height - 3),
          2.5,
          Paint()
            ..color = isDark ? AppPalette.darkTextMuted : AppPalette.shadow,
        );
        continue;
      }
      final top = yFor(hours);
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTRB(
          centerX - barWidth / 2,
          top,
          centerX + barWidth / 2,
          size.height,
        ),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = achieved[i]
              ? AppPalette.accent
              : AppPalette.accentRing.withValues(alpha: 0.35),
      );

      final label = TextPainter(
        text: TextSpan(text: hours.toStringAsFixed(1), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        Offset(centerX - label.width / 2, top - label.height - 2),
      );
    }

    // 목표선 (점선)
    final goalY = yFor(goalHours);
    final dashPaint = Paint()
      ..color = AppPalette.accent
      ..strokeWidth = 1.2;
    const dash = 5.0;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawLine(
        Offset(x, goalY),
        Offset(math.min(x + dash, size.width), goalY),
        dashPaint,
      );
    }
    final goalLabel = TextPainter(
      text: TextSpan(text: '${goalHours.round()}h', style: goalLabelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    goalLabel.paint(
      canvas,
      Offset(size.width - goalLabel.width, goalY - goalLabel.height - 1),
    );
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => true;
}

class _MonthlyCalendar extends StatefulWidget {
  const _MonthlyCalendar({required this.stats});

  final FastingStats stats;

  @override
  State<_MonthlyCalendar> createState() => _MonthlyCalendarState();
}

class _MonthlyCalendarState extends State<_MonthlyCalendar> {
  late DateTime _month = DateTime(
    widget.stats.now.year,
    widget.stats.now.month,
  );

  @override
  Widget build(BuildContext context) {
    final stats = widget.stats;
    final today = dateOnly(stats.now);
    final firstDay = DateTime(_month.year, _month.month);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leadingBlanks = firstDay.weekday % 7; // 일요일 시작
    final isCurrentMonth =
        _month.year == today.year && _month.month == today.month;

    var achievedCount = 0;
    var elapsedDays = 0;
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_month.year, _month.month, d);
      if (date.isAfter(today)) {
        break;
      }
      elapsedDays++;
      if (stats.dayOf(date).achieved) {
        achievedCount++;
      }
    }

    final cells = <Widget>[
      for (var i = 0; i < leadingBlanks; i++) const SizedBox.shrink(),
      for (var d = 1; d <= daysInMonth; d++)
        _CalendarDay(
          day: d,
          data: stats.dayOf(DateTime(_month.year, _month.month, d)),
          isToday: DateTime(_month.year, _month.month, d) == today,
          isFuture: DateTime(_month.year, _month.month, d).isAfter(today),
        ),
    ];

    return Column(
      children: [
        Row(
          children: [
            _MonthArrow(
              icon: Icons.chevron_left_rounded,
              onTap: () => setState(() {
                _month = DateTime(_month.year, _month.month - 1);
              }),
            ),
            Expanded(
              child: Text(
                '${_month.year}년 ${_month.month}월',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _primaryText(context),
                ),
              ),
            ),
            _MonthArrow(
              icon: Icons.chevron_right_rounded,
              onTap: isCurrentMonth
                  ? null
                  : () => setState(() {
                      _month = DateTime(_month.year, _month.month + 1);
                    }),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: const ['일', '월', '화', '수', '목', '금', '토']
              .map(
                (label) => Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppPalette.textMuted),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 0,
          children: cells,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const _Legend(color: AppPalette.accent, label: '목표 달성'),
            const SizedBox(width: 14),
            const _Legend(
              color: AppPalette.accentSurface,
              label: '단식 기록',
              bordered: true,
            ),
            const Spacer(),
            Text(
              '$elapsedDays일 중 $achievedCount일 달성',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppPalette.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon),
      color: _primaryText(context),
      disabledColor: _secondaryText(context).withValues(alpha: 0.3),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.data,
    required this.isToday,
    required this.isFuture,
  });

  final int day;
  final DailyFasting data;
  final bool isToday;
  final bool isFuture;

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);
    final Color background;
    final Color textColor;
    if (data.achieved) {
      background = AppPalette.accent;
      textColor = AppPalette.white;
    } else if (data.hasRecord) {
      background = isDark
          ? AppPalette.accent.withValues(alpha: 0.2)
          : AppPalette.accentSurface;
      textColor = AppPalette.accent;
    } else {
      background = Colors.transparent;
      textColor = isFuture
          ? _secondaryText(context).withValues(alpha: 0.4)
          : _primaryText(context);
    }

    return Center(
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: background,
          border: isToday
              ? Border.all(color: AppPalette.accent, width: 1.5)
              : data.hasRecord && !data.achieved
              ? Border.all(color: AppPalette.accentRing.withValues(alpha: 0.6))
              : null,
        ),
        child: Text(
          '$day',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 13,
            fontWeight: data.hasRecord || isToday
                ? FontWeight.w700
                : FontWeight.w400,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    this.bordered = false,
  });

  final Color color;
  final String label;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: bordered
                ? Border.all(
                    color: AppPalette.accentRing.withValues(alpha: 0.6),
                  )
                : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: _secondaryText(context),
          ),
        ),
      ],
    );
  }
}

class _WeightTrend extends StatelessWidget {
  const _WeightTrend({required this.logs});

  /// 최신순으로 정렬된 체중 기록.
  final List<WeightLog> logs;

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            '기록 탭에서 체중을 입력하면 변화를 보여드려요',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: _secondaryText(context),
            ),
          ),
        ),
      );
    }

    final recent = logs.take(14).toList().reversed.toList();
    final first = recent.first;
    final last = recent.last;
    final diff = last.weightKg - logs.last.weightKg;
    final diffLabel = diff < 0
        ? '시작 대비 ${AppFormatters.formatWeight(diff.abs())}kg 감량'
        : diff > 0
        ? '시작 대비 ${AppFormatters.formatWeight(diff)}kg 증가'
        : '시작 대비 변화 없음';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${AppFormatters.formatWeight(last.weightKg)}kg',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _primaryText(context),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                diffLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: diff < 0 ? AppPalette.accent : _secondaryText(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          width: double.infinity,
          child: CustomPaint(
            painter: _LineChartPainter(
              values: recent.map((log) => log.weightKg).toList(),
              isDark: _isDark(context),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              AppFormatters.formatShortDate(first.recordedAt),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: _secondaryText(context),
              ),
            ),
            const Spacer(),
            Text(
              AppFormatters.formatShortDate(last.recordedAt),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: _secondaryText(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({required this.values, required this.isDark});

  final List<double> values;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = math.max(maxValue - minValue, 0.5);
    const verticalPadding = 10.0;

    Offset pointAt(int index) {
      final x = values.length == 1
          ? size.width / 2
          : size.width * index / (values.length - 1);
      final normalized = (values[index] - minValue) / range;
      final y =
          verticalPadding +
          (size.height - verticalPadding * 2) * (1 - normalized);
      return Offset(x, y);
    }

    final gridPaint = Paint()
      ..color = isDark ? AppPalette.darkBorder : AppPalette.surface
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final path = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(pointAt(i).dx, pointAt(i).dy);
    }

    final fill = Path.from(path)
      ..lineTo(pointAt(values.length - 1).dx, size.height)
      ..lineTo(pointAt(0).dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppPalette.accent.withValues(alpha: 0.25),
            AppPalette.accent.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = AppPalette.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < values.length; i++) {
      final isLast = i == values.length - 1;
      canvas.drawCircle(
        pointAt(i),
        isLast ? 4.5 : 2.5,
        Paint()..color = isLast ? AppPalette.accent : AppPalette.accentRing,
      );
      if (isLast) {
        canvas.drawCircle(
          pointAt(i),
          2,
          Paint()
            ..color = isDark ? AppPalette.darkCardBackground : AppPalette.white,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}
