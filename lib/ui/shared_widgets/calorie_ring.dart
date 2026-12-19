import 'dart:math' as math;

import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../data/models/daily_summary.dart';

/// Circular calorie progress chart with overflow-protected [0.0, 1.0] arc
/// and distinct over-limit warning styling (`colorScheme.error` + warning icon).
class CalorieRing extends StatelessWidget {
  const CalorieRing({
    super.key,
    required this.summary,
    this.size = 188,
  });

  final DailySummary summary;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final isOver = summary.isCaloriesOver;
    final activeColor = isOver ? colors.error : colors.primary;
    final trackColor = isOver
        ? colors.errorContainer.withValues(alpha: 0.45)
        : colors.surfaceContainerHighest;

    // Clamped strictly to [0.0, 1.0] to prevent visual overflow.
    final clampedProgress = summary.calorieProgress.clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _CalorieRingPainter(
                  progress: clampedProgress,
                  activeColor: activeColor,
                  trackColor: trackColor,
                  strokeWidth: 15,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isOver) ...[
                      Icon(
                        Icons.warning_amber_rounded,
                        color: colors.error,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                    ],
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        summary.consumedCalories.round().toString(),
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isOver ? colors.error : colors.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      '${l10n.dashboardOfTarget(summary.targetCalories.round().toString())} ${l10n.commonKcal}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: isOver
                ? colors.errorContainer
                : colors.primaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isOver) ...[
                Icon(
                  Icons.warning_rounded,
                  size: 16,
                  color: colors.onErrorContainer,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                isOver
                    ? l10n.dashboardOverTargetKcal(
                        summary.caloriesOverAmount.round().toString(),
                      )
                    : l10n.dashboardRemainingKcal(
                        summary.caloriesRemaining.round().toString(),
                      ),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isOver
                      ? colors.onErrorContainer
                      : colors.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CalorieRingPainter extends CustomPainter {
  _CalorieRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
