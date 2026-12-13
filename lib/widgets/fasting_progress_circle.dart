import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../utils/app_formatters.dart';

class FastingProgressCircle extends StatelessWidget {
  const FastingProgressCircle({
    super.key,
    required this.fastingDuration,
    required this.goalHours,
    required this.isActive,
    required this.title,
    this.statusLabel,
    this.statusHighlighted = false,
  });

  final Duration fastingDuration;
  final int goalHours;
  final bool isActive;
  final String title;

  /// 시간 아래에 보여줄 목표 진행 상태 (예: "72% · 4시간 18분 남음").
  final String? statusLabel;
  final bool statusHighlighted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final goalDuration = Duration(hours: goalHours);
    final totalProgress = goalDuration == Duration.zero
        ? 0.0
        : fastingDuration.inSeconds / goalDuration.inSeconds;
    final rawProgress = totalProgress.clamp(0.0, 1.0).toDouble();
    final progress = !isActive
        ? 0.0
        : rawProgress == 0 && fastingDuration > Duration.zero
        ? 0.01
        : rawProgress;
    final rawOvertimeProgress = totalProgress <= 1
        ? 0.0
        : (totalProgress - 1).clamp(0.0, 1.0).toDouble();
    final overtimeProgress = isActive && rawOvertimeProgress > 0
        ? math.max(rawOvertimeProgress, 0.01)
        : 0.0;

    return SizedBox(
      width: 270,
      height: 270,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? AppPalette.darkSurface : AppPalette.background,
          border: Border.all(
            color: isDark ? AppPalette.darkBorder : AppPalette.white,
            width: 4,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? AppPalette.darkShadow : AppPalette.shadow)
                  .withValues(alpha: isDark ? 0.6 : 0.25),
              blurRadius: isDark ? 24 : 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _CirclePainter(
                  progress: progress,
                  overtimeProgress: overtimeProgress,
                  isActive: isActive,
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                    color: isDark
                        ? AppPalette.darkTextPrimary
                        : AppPalette.textPrimary,
                  ),
                ),
                Text(
                  AppFormatters.formatDigitalDuration(fastingDuration),
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontSize: 40,
                    fontWeight: FontWeight.w300,
                    height: 1.5,
                    letterSpacing: -0.8,
                    color: isDark
                        ? AppPalette.darkTextPrimary
                        : AppPalette.textPrimary,
                  ),
                ),
                if (statusLabel != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusHighlighted
                          ? AppPalette.accent
                          : (isDark
                                ? AppPalette.darkCardHighlight
                                : AppPalette.white),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: statusHighlighted
                            ? AppPalette.white
                            : AppPalette.accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  const _CirclePainter({
    required this.progress,
    required this.overtimeProgress,
    required this.isActive,
  });

  final double progress;
  final double overtimeProgress;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 5.5;
    const borderWidth = 4.0;
    final rect = Rect.fromLTWH(
      borderWidth / 2,
      borderWidth / 2,
      size.width - borderWidth,
      size.height - borderWidth,
    );

    final progressPaint = Paint()
      ..color = AppPalette.accentRing
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    if (isActive && progress > 0) {
      const startAngle = -math.pi / 2;
      final sweepAngle = math.pi * 2 * progress;

      if (progress >= 1) {
        canvas.drawOval(rect, progressPaint);
      } else {
        canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);
      }

      if (overtimeProgress > 0) {
        final overtimeSweepAngle = math.pi * 2 * overtimeProgress;
        final overtimeEndStop = overtimeProgress.clamp(0.001, 1.0).toDouble();
        final overtimeMidStop = (overtimeEndStop * 0.58)
            .clamp(0.0, overtimeEndStop)
            .toDouble();

        final overtimePaint = Paint()
          ..shader = SweepGradient(
            startAngle: startAngle,
            endAngle: startAngle + (math.pi * 2),
            colors: [
              AppPalette.accentRing.withValues(alpha: 0.12),
              AppPalette.accentSoft.withValues(alpha: 0.44),
              AppPalette.accent.withValues(alpha: 0.95),
            ],
            stops: [0.0, overtimeMidStop, overtimeEndStop],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = strokeWidth;

        canvas.drawArc(
          rect,
          startAngle,
          overtimeSweepAngle,
          false,
          overtimePaint,
        );
      }

      return;
    }

    final dotPaint = Paint()..color = AppPalette.accentRing;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final dotOffset = Offset(center.dx, center.dy - radius);
    canvas.drawCircle(dotOffset, 3, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _CirclePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.overtimeProgress != overtimeProgress ||
        oldDelegate.isActive != isActive;
  }
}
