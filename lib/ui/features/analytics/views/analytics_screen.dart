import 'dart:math' as math;

import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/analytics_summary.dart';
import '../view_models/analytics_view_model.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AnalyticsViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localeName = Localizations.localeOf(context).languageCode;
    final summary = vm.summary;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsTitle)),
      body: RefreshIndicator(
        onRefresh: vm.load,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 28),
          children: [
            // Weekly / Monthly Toggle
            SegmentedButton<AnalyticsPeriod>(
              segments: [
                ButtonSegment(
                  value: AnalyticsPeriod.weekly,
                  label: Text(l10n.analyticsWeekly),
                  icon: const Icon(Icons.view_week_outlined),
                ),
                ButtonSegment(
                  value: AnalyticsPeriod.monthly,
                  label: Text(l10n.analyticsMonthly),
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              ],
              selected: {vm.period},
              onSelectionChanged: (set) => vm.setPeriod(set.first),
            ),

            // Month Navigator (Monthly View Only)
            if (vm.period == AnalyticsPeriod.monthly) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      TextButton.icon(
                        onPressed: vm.isLoading ? null : vm.previousMonth,
                        icon: const Icon(Icons.chevron_left_rounded),
                        label: Text(l10n.analyticsPrevMonth),
                      ),
                      Expanded(
                        child: Text(
                          DateFormat.yMMMM(localeName).format(vm.selectedMonth),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: (!vm.canGoNextMonth || vm.isLoading)
                            ? null
                            : vm.nextMonth,
                        icon: const Icon(Icons.chevron_right_rounded),
                        iconAlignment: IconAlignment.end,
                        label: Text(l10n.analyticsNextMonth),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),

            if (vm.isLoading && summary == null)
              const Padding(
                padding: EdgeInsetsDirectional.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (summary == null || summary.totalMealsLogged == 0)
              Card(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.insights_rounded,
                        size: 48,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.analyticsNoData,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Summary KPI Card
              _SummaryCard(
                summary: summary,
                isMonthly: vm.period == AnalyticsPeriod.monthly,
              ),
              const SizedBox(height: 14),

              // Calorie Comparison Chart (Weekly BarChart / Monthly LineChart with null gaps)
              Card(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.analyticsCalorieChartTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${l10n.analyticsDailyTarget}: ${summary.dailyCalorieTarget.round()} ${l10n.commonKcal}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 220,
                        child: vm.period == AnalyticsPeriod.weekly
                            ? _WeeklyCalorieBarChart(
                                summary: summary,
                                localeName: localeName,
                              )
                            : _MonthlyCalorieTrendChart(summary: summary),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.analyticsUnloggedGapNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Macro Distribution Chart
              _MacroDistributionCard(summary: summary),

              // Weekly Breakdown inside Monthly view
              if (vm.period == AnalyticsPeriod.monthly &&
                  summary.weeklyBreakdown.isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.analyticsWeeklyBreakdown,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...summary.weeklyBreakdown.map((week) {
                          final rangeText =
                              '${DateFormat.MMMd(localeName).format(week.startDate)} – ${DateFormat.MMMd(localeName).format(week.endDate)}';
                          final avgText = week.averageDailyCalories != null
                              ? '${week.averageDailyCalories!.round()} ${l10n.commonKcal}'
                              : '—';
                          return ListTile(
                            contentPadding: EdgeInsetsDirectional.zero,
                            title: Text(
                              '${l10n.analyticsWeekLabel(week.weekNumber)} ($rangeText)',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${l10n.analyticsTotalMeals}: ${week.totalMeals} · ${l10n.analyticsLoggedDays}: ${week.loggedDays}',
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  avgText,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: colors.primary,
                                  ),
                                ),
                                Text(
                                  l10n.analyticsAvgDailyCalories,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.summary,
    required this.isMonthly,
  });

  final AnalyticsSummary summary;
  final bool isMonthly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isMonthly
                  ? l10n.analyticsMonthlySummary
                  : l10n.analyticsWeeklySummary,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _KpiTile(
                  label: l10n.analyticsAvgDailyCalories,
                  value: summary.averageDailyCalories != null
                      ? '${summary.averageDailyCalories!.round()} ${l10n.commonKcal}'
                      : '—',
                  color: colors.primary,
                ),
                _KpiTile(
                  label: l10n.analyticsTotalMeals,
                  value: '${summary.totalMealsLogged}',
                  color: colors.secondary,
                ),
                _KpiTile(
                  label: l10n.analyticsLoggedDays,
                  value:
                      '${summary.loggedDaysCount}/${summary.dailyPoints.length}',
                  color: colors.tertiary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _WeeklyCalorieBarChart extends StatelessWidget {
  const _WeeklyCalorieBarChart({
    required this.summary,
    required this.localeName,
  });

  final AnalyticsSummary summary;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxLogged = summary.dailyPoints
        .map((p) => p.consumedCalories ?? 0.0)
        .fold<double>(0.0, math.max);
    final maxY = math.max(maxLogged, summary.dailyCalorieTarget) * 1.2;

    return BarChart(
      BarChartData(
        maxY: maxY > 0 ? maxY : 2500,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: summary.dailyCalorieTarget,
              color: colors.secondary,
              strokeWidth: 2,
              dashArray: [6, 4],
            ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (v, _) => Text(
                v.round().toString(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) {
                final idx = value.toInt();
                if (idx < 0 || idx >= summary.dailyPoints.length) {
                  return const SizedBox.shrink();
                }
                final dt = summary.dailyPoints[idx].date;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(top: 6),
                  child: Text(
                    DateFormat.E(localeName).format(dt),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(summary.dailyPoints.length, (i) {
          final point = summary.dailyPoints[i];
          final value = point.consumedCalories;
          final isOver =
              value != null && value > summary.dailyCalorieTarget;

          // Unlogged day (`null`) renders with an empty rod list (visual gap)
          return BarChartGroupData(
            x: i,
            barRods: value == null
                ? []
                : [
                    BarChartRodData(
                      toY: value,
                      width: 18,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                      color: isOver ? colors.error : colors.primary,
                    ),
                  ],
          );
        }),
      ),
    );
  }
}

class _MonthlyCalorieTrendChart extends StatelessWidget {
  const _MonthlyCalorieTrendChart({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxLogged = summary.dailyPoints
        .map((p) => p.consumedCalories ?? 0.0)
        .fold<double>(0.0, math.max);
    final maxY = math.max(maxLogged, summary.dailyCalorieTarget) * 1.2;

    // Unlogged days map to `FlSpot.nullSpot` so fl_chart draws true gaps, not 0.0.
    final spots = List.generate(summary.dailyPoints.length, (i) {
      final cals = summary.dailyPoints[i].consumedCalories;
      if (cals == null) return FlSpot.nullSpot;
      return FlSpot((i + 1).toDouble(), cals);
    });

    return LineChart(
      LineChartData(
        minX: 1,
        maxX: summary.dailyPoints.length.toDouble(),
        minY: 0,
        maxY: maxY > 0 ? maxY : 2500,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: summary.dailyCalorieTarget,
              color: colors.secondary,
              strokeWidth: 2,
              dashArray: [6, 4],
            ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (v, _) => Text(
                v.round().toString(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              getTitlesWidget: (v, _) => Text(
                v.round().toString(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: colors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}

class _MacroDistributionCard extends StatelessWidget {
  const _MacroDistributionCard({required this.summary});

  final AnalyticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.analyticsMacroChartTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 34,
                      sectionsSpace: 2,
                      sections: [
                        PieChartSectionData(
                          value: summary.totalProteinG,
                          color: AppTheme.proteinColor,
                          title: '${summary.proteinPercent.round()}%',
                          radius: 36,
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        PieChartSectionData(
                          value: summary.totalCarbsG,
                          color: AppTheme.carbsColor,
                          title: '${summary.carbsPercent.round()}%',
                          radius: 36,
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        PieChartSectionData(
                          value: summary.totalFatsG,
                          color: AppTheme.fatsColor,
                          title: '${summary.fatsPercent.round()}%',
                          radius: 36,
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LegendRow(
                        color: AppTheme.proteinColor,
                        label: l10n.macroProtein,
                        grams:
                            '${summary.totalProteinG.round()} ${l10n.commonGrams}',
                        percent: '${summary.proteinPercent.round()}%',
                      ),
                      const SizedBox(height: 10),
                      _LegendRow(
                        color: AppTheme.carbsColor,
                        label: l10n.macroCarbs,
                        grams:
                            '${summary.totalCarbsG.round()} ${l10n.commonGrams}',
                        percent: '${summary.carbsPercent.round()}%',
                      ),
                      const SizedBox(height: 10),
                      _LegendRow(
                        color: AppTheme.fatsColor,
                        label: l10n.macroFats,
                        grams:
                            '${summary.totalFatsG.round()} ${l10n.commonGrams}',
                        percent: '${summary.fatsPercent.round()}%',
                      ),
                    ],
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

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.grams,
    required this.percent,
  });

  final Color color;
  final String label;
  final String grams;
  final String percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          '$grams ($percent)',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
