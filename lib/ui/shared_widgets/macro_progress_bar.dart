import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Horizontal macronutrient progress bar with independent over-limit styling.
/// Visual fill is strictly clamped to `[0.0, 1.0]` while actual consumed grams
/// and over-limit excess are always shown numerically.
class MacroProgressBar extends StatelessWidget {
  const MacroProgressBar({
    super.key,
    required this.label,
    required this.consumedGrams,
    required this.targetGrams,
    required this.normalColor,
  });

  final String label;
  final double consumedGrams;
  final double targetGrams;
  final Color normalColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final isOver = consumedGrams > targetGrams;
    final overGrams = isOver ? consumedGrams - targetGrams : 0.0;
    final clampedRatio =
        targetGrams > 0 ? (consumedGrams / targetGrams).clamp(0.0, 1.0) : 0.0;
    final barColor = isOver ? colors.error : normalColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (isOver) ...[
              Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: colors.error,
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isOver ? colors.error : colors.onSurface,
                ),
              ),
            ),
            Text(
              '${consumedGrams.round()} / ${targetGrams.round()} ${l10n.commonGrams}',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isOver ? colors.error : colors.onSurfaceVariant,
              ),
            ),
            if (isOver) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.dashboardMacroOver(overGrams.round().toString()),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: clampedRatio,
            minHeight: 9,
            backgroundColor: isOver
                ? colors.errorContainer.withValues(alpha: 0.45)
                : colors.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}
