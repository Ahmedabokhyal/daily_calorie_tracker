import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../core/localization/l10n_extensions.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/meal_entry.dart';

/// Displays a logged meal entry on the Dashboard.
/// Tapping opens `EditMealScreen`; supports quick deletion.
class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
    required this.onDelete,
  });

  final MealEntry meal;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final quantityStr = meal.quantity == meal.quantity.roundToDouble()
        ? meal.quantity.round().toString()
        : meal.quantity.toStringAsFixed(1);

    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            meal.foodName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (meal.isAiEstimated) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.secondaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 11,
                                  color: colors.onSecondaryContainer,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  l10n.editMealAiBadge,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color: colors.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$quantityStr ${meal.unit.label(l10n)} · ${meal.weightGrams.round()} ${l10n.commonGrams}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _MacroChip(
                          label: 'P ${meal.proteinG.round()}${l10n.commonGrams}',
                          color: AppTheme.proteinColor,
                        ),
                        _MacroChip(
                          label: 'C ${meal.carbsG.round()}${l10n.commonGrams}',
                          color: AppTheme.carbsColor,
                        ),
                        _MacroChip(
                          label: 'F ${meal.fatsG.round()}${l10n.commonGrams}',
                          color: AppTheme.fatsColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${meal.calories.round()}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    l10n.commonKcal,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              IconButton(
                tooltip: l10n.commonDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: colors.onSurfaceVariant,
                  size: 20,
                ),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  const _MacroChip({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
