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
  });

  final Duration fastingDuration;
  final int goalHours;
  final bool isActive;
  final String title;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rawProgress = goalHours == 0
        ? 0.0
        : (fastingDuration.inSeconds / (goalHours * 3600)).clamp(0.0, 1.0);
    final progress = !isActive
        ? 0.0
        : rawProgress == 0 && fastingDuration > Duration.zero
        ? 0.01
        : rawProgress;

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
                painter: _CirclePainter(progress: progress, isActive: isActive),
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
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  const _CirclePainter({required this.progress, required this.isActive});

  final double progress;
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
      canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);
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
    return oldDelegate.progress != progress || oldDelegate.isActive != isActive;
  }
}
