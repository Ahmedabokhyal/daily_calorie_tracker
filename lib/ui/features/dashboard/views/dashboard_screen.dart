import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/daily_summary.dart';
import '../../../../data/models/meal_entry.dart';
import '../../../shared_widgets/calorie_ring.dart';
import '../../../shared_widgets/macro_progress_bar.dart';
import '../../../shared_widgets/meal_card.dart';
import '../../../shared_widgets/quick_action_card.dart';
import '../view_models/dashboard_view_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _openQuickAction(
    BuildContext context,
    String routePath,
    DashboardViewModel vm,
  ) async {
    final savedMeal = await context.push<MealEntry>(
      routePath,
      extra: vm.selectedDate,
    );
    if (savedMeal != null && context.mounted) {
      _showSavedMealSnackBar(context, vm, savedMeal);
    }
  }

  void _showSavedMealSnackBar(
    BuildContext context,
    DashboardViewModel vm,
    MealEntry meal,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        content: Row(
          children: [
            Expanded(
              child: Text(
                l10n.dashboardMealSaved(
                  meal.foodName,
                  meal.calories.round().toString(),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                messenger.hideCurrentSnackBar();
                context.push('/edit-meal', extra: meal);
              },
              child: Text(
                l10n.commonEdit,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.inversePrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () async {
            await vm.deleteMeal(meal);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.dashboardMealUndone)),
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _handleDeleteMeal(
    BuildContext context,
    DashboardViewModel vm,
    MealEntry meal,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    await vm.deleteMeal(meal);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.dashboardMealDeleted(meal.foodName)),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () => vm.restoreMeal(meal),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, DashboardViewModel vm) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      vm.selectDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final summary = vm.summary;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          if (!vm.isToday)
            TextButton(
              onPressed: vm.goToToday,
              child: Text(l10n.commonToday),
            ),
        ],
      ),
      body: summary == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => vm.refreshAiInsight(force: true),
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 28),
                children: [
                  // 1. Date Selector Bar
                  _DateSelectorBar(
                    selectedDate: vm.selectedDate,
                    isToday: vm.isToday,
                    onPrevious: vm.previousDay,
                    onNext: vm.isToday ? null : vm.nextDay,
                    onPickDate: () => _pickDate(context, vm),
                  ),
                  const SizedBox(height: 12),

                  // 2. Calorie Ring & Independent Macro Progress Bars
                  Card(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(18),
                      child: Column(
                        children: [
                          CalorieRing(summary: summary),
                          const SizedBox(height: 20),
                          MacroProgressBar(
                            label: l10n.macroProtein,
                            consumedGrams: summary.consumedProteinG,
                            targetGrams: summary.targetProteinG,
                            normalColor: AppTheme.proteinColor,
                          ),
                          const SizedBox(height: 12),
                          MacroProgressBar(
                            label: l10n.macroCarbs,
                            consumedGrams: summary.consumedCarbsG,
                            targetGrams: summary.targetCarbsG,
                            normalColor: AppTheme.carbsColor,
                          ),
                          const SizedBox(height: 12),
                          MacroProgressBar(
                            label: l10n.macroFats,
                            consumedGrams: summary.consumedFatsG,
                            targetGrams: summary.targetFatsG,
                            normalColor: AppTheme.fatsColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Three Separate Quick Actions Displayed Directly on Dashboard
                  Text(
                    l10n.dashboardQuickActions,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.camera_alt_rounded,
                          title: l10n.actionScanMeal,
                          subtitle: l10n.actionScanMealSub,
                          accentColor: colors.primary,
                          onTap: () =>
                              _openQuickAction(context, '/scan-meal', vm),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.qr_code_scanner_rounded,
                          title: l10n.actionBarcode,
                          subtitle: l10n.actionBarcodeSub,
                          accentColor: colors.secondary,
                          onTap: () =>
                              _openQuickAction(context, '/barcode-scan', vm),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: QuickActionCard(
                          icon: Icons.edit_note_rounded,
                          title: l10n.actionAddManual,
                          subtitle: l10n.actionAddManualSub,
                          accentColor: colors.tertiary,
                          onTap: () =>
                              _openQuickAction(context, '/add-manual', vm),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 4. AI Daily Insight Card
                  _AiInsightCard(
                    insight: vm.aiInsight,
                    isLoading: vm.isLoadingInsight,
                    hasMeals: summary.meals.isNotEmpty,
                    onRefresh: () => vm.refreshAiInsight(force: true),
                  ),
                  const SizedBox(height: 20),

                  // 5. Categorized Meal List (Breakfast, Lunch, Dinner, Snacks)
                  if (vm.isLoadingMeals && summary.meals.isEmpty)
                    const Padding(
                      padding: EdgeInsetsDirectional.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (summary.meals.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Icons.restaurant_menu_rounded,
                              size: 40,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.dashboardNoMealsDay,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._buildMealSections(context, vm, summary, l10n, theme),
                ],
              ),
            ),
    );
  }

  List<Widget> _buildMealSections(
    BuildContext context,
    DashboardViewModel vm,
    DailySummary summary,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final grouped = summary.mealsByType;
    final widgets = <Widget>[];

    for (final type in MealType.values) {
      final list = grouped[type] ?? const <MealEntry>[];
      if (list.isEmpty) continue;

      final sectionCalories =
          list.fold<double>(0.0, (sum, item) => sum + item.calories);

      widgets.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 8, bottom: 8),
          child: Row(
            children: [
              Icon(_mealTypeIcon(type), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  type.label(l10n),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${sectionCalories.round()} ${l10n.commonKcal}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );

      for (final meal in list) {
        widgets.add(
          MealCard(
            meal: meal,
            onTap: () => context.push('/edit-meal', extra: meal),
            onDelete: () => _handleDeleteMeal(context, vm, meal),
          ),
        );
      }
    }

    return widgets;
  }

  IconData _mealTypeIcon(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Icons.wb_sunny_outlined;
      case MealType.lunch:
        return Icons.lunch_dining_outlined;
      case MealType.dinner:
        return Icons.dinner_dining_outlined;
      case MealType.snacks:
        return Icons.cookie_outlined;
    }
  }
}

class _DateSelectorBar extends StatelessWidget {
  const _DateSelectorBar({
    required this.selectedDate,
    required this.isToday,
    required this.onPrevious,
    required this.onNext,
    required this.onPickDate,
  });

  final DateTime selectedDate;
  final bool isToday;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).languageCode;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final isYesterday = selectedDate.year == yesterday.year &&
        selectedDate.month == yesterday.month &&
        selectedDate.day == yesterday.day;

    final formatted = DateFormat.yMMMEd(localeName).format(selectedDate);
    final label = isToday
        ? '${l10n.commonToday} · $formatted'
        : isYesterday
            ? '${l10n.commonYesterday} · $formatted'
            : formatted;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: onPrevious,
            ),
            Expanded(
              child: TextButton.icon(
                onPressed: onPickDate,
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: onNext,
            ),
          ],
        ),
      ),
    );
  }
}

class _AiInsightCard extends StatelessWidget {
  const _AiInsightCard({
    required this.insight,
    required this.isLoading,
    required this.hasMeals,
    required this.onRefresh,
  });

  final String? insight;
  final bool isLoading;
  final bool hasMeals;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Card(
      color: colors.secondaryContainer.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.auto_awesome_rounded, color: colors.secondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.dashboardAiInsightTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isLoading)
                    Text(
                      l10n.dashboardAiInsightLoading,
                      style: theme.textTheme.bodySmall,
                    )
                  else
                    Text(
                      insight ?? l10n.dashboardAiInsightEmpty,
                      style: theme.textTheme.bodyMedium,
                    ),
                ],
              ),
            ),
            if (hasMeals)
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                onPressed: isLoading ? null : onRefresh,
              ),
          ],
        ),
      ),
    );
  }
}
