import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/repositories/profile_repository.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../view_models/onboarding_view_model.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => OnboardingViewModel(ctx.read<ProfileRepository>()),
      child: const _OnboardingBody(),
    );
  }
}

class _OnboardingBody extends StatefulWidget {
  const _OnboardingBody();

  @override
  State<_OnboardingBody> createState() => _OnboardingBodyState();
}

class _OnboardingBodyState extends State<_OnboardingBody> {
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  final _bodyFatCtrl = TextEditingController();
  final _muscleMassCtrl = TextEditingController();
  final _inBodyBmrCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _bodyFatCtrl.dispose();
    _muscleMassCtrl.dispose();
    _inBodyBmrCtrl.dispose();
    super.dispose();
  }

  void _nextFromStep1(OnboardingViewModel vm) {
    if (!_step1Key.currentState!.validate()) return;
    vm.completeStep1(
      nameInput: _nameCtrl.text,
      ageInput: int.parse(_ageCtrl.text.trim()),
      heightInput: double.parse(_heightCtrl.text.trim()),
      weightInput: double.parse(_weightCtrl.text.trim()),
    );
  }

  void _nextFromStep2(OnboardingViewModel vm, {required bool skip}) {
    if (skip || !vm.hasInBodyReport) {
      vm.completeStep2(includeInBody: false);
      return;
    }
    if (!_step2Key.currentState!.validate()) return;
    vm.completeStep2(
      includeInBody: true,
      bodyFat: _parseOptional(_bodyFatCtrl.text),
      muscleMass: _parseOptional(_muscleMassCtrl.text),
      bmr: _parseOptional(_inBodyBmrCtrl.text),
    );
  }

  Future<void> _finish(OnboardingViewModel vm) async {
    final authVm = context.read<AuthViewModel>();
    final user = authVm.user;
    if (user == null) return;

    final ok = await vm.saveProfile(
      uid: user.uid,
      email: user.email ?? '',
    );
    if (!mounted) return;
    if (!ok) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errGeneric)),
      );
    }
  }

  double? _parseOptional(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OnboardingViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: vm.currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: vm.isSaving ? null : vm.goBack,
              )
            : null,
        title: Text(
          switch (vm.currentStep) {
            0 => l10n.onboardingStep1Title,
            1 => l10n.onboardingStep2Title,
            _ => l10n.onboardingStep3Title,
          },
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (vm.currentStep + 1) / 3.0,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(20),
          child: switch (vm.currentStep) {
            0 => _buildStep1(vm, l10n, theme, colors),
            1 => _buildStep2(vm, l10n, theme, colors),
            _ => _buildStep3(vm, l10n, theme, colors),
          },
        ),
      ),
    );
  }

  Widget _buildStep1(
    OnboardingViewModel vm,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Form(
      key: _step1Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.onboardingStep1Subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.fieldName,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? l10n.valRequiredField : null,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.fieldGender,
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          SegmentedButton<Gender>(
            segments: [
              ButtonSegment(
                value: Gender.male,
                label: Text(Gender.male.label(l10n)),
                icon: const Icon(Icons.male_rounded),
              ),
              ButtonSegment(
                value: Gender.female,
                label: Text(Gender.female.label(l10n)),
                icon: const Icon(Icons.female_rounded),
              ),
            ],
            selected: {vm.gender},
            onSelectionChanged: (set) => vm.setGender(set.first),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.fieldAge),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return l10n.valRequiredField;
                    }
                    final n = int.tryParse(v.trim());
                    if (n == null) return l10n.valInvalidNumber;
                    if (n < 10 || n > 120) return l10n.valAgeRange;
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _heightCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: l10n.fieldHeight),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return l10n.valRequiredField;
                    }
                    final n = double.tryParse(v.trim());
                    if (n == null) return l10n.valInvalidNumber;
                    if (n < 80 || n > 250) return l10n.valHeightRange;
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _weightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.fieldWeight,
              prefixIcon: const Icon(Icons.monitor_weight_outlined),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return l10n.valRequiredField;
              final n = double.tryParse(v.trim());
              if (n == null) return l10n.valInvalidNumber;
              if (n < 25 || n > 300) return l10n.valWeightRange;
              return null;
            },
          ),
          const SizedBox(height: 18),
          Text(
            l10n.fieldActivityLevel,
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          ...ActivityLevel.values.map((level) {
            final selected = vm.activityLevel == level;
            return Card(
              margin: const EdgeInsetsDirectional.only(bottom: 8),
              color: selected ? colors.primaryContainer.withValues(alpha: 0.45) : null,
              child: RadioListTile<ActivityLevel>(
                value: level,
                groupValue: vm.activityLevel,
                onChanged: (v) {
                  if (v != null) vm.setActivityLevel(v);
                },
                title: Text(
                  level.label(l10n),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(level.description(l10n)),
              ),
            );
          }),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _nextFromStep1(vm),
            child: Text(l10n.commonNext),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2(
    OnboardingViewModel vm,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Form(
      key: _step2Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.onboardingStep2Subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.onboardingHasInBodyQuestion,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: true,
                        label: Text(l10n.commonYes),
                        icon: const Icon(Icons.check_circle_outline_rounded),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text(l10n.commonNo),
                        icon: const Icon(Icons.skip_next_rounded),
                      ),
                    ],
                    selected: {vm.hasInBodyReport},
                    onSelectionChanged: (set) =>
                        vm.setHasInBodyReport(set.first),
                  ),
                ],
              ),
            ),
          ),
          if (vm.hasInBodyReport) ...[
            const SizedBox(height: 16),
            Text(
              l10n.onboardingInBodyNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _bodyFatCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${l10n.fieldBodyFat} (${l10n.commonOptional})',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = double.tryParse(v.trim());
                if (n == null) return l10n.valInvalidNumber;
                if (n < 3 || n > 70) return l10n.valBodyFatRange;
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _muscleMassCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${l10n.fieldMuscleMass} (${l10n.commonOptional})',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = double.tryParse(v.trim());
                if (n == null) return l10n.valInvalidNumber;
                if (n < 5 || n > 120) return l10n.valMuscleMassRange;
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _inBodyBmrCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${l10n.fieldBmr} (${l10n.commonOptional})',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = double.tryParse(v.trim());
                if (n == null) return l10n.valInvalidNumber;
                if (n < 500 || n > 5000) return l10n.valBmrRange;
                return null;
              },
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _nextFromStep2(vm, skip: !vm.hasInBodyReport),
            child: Text(vm.hasInBodyReport ? l10n.commonNext : l10n.commonSkip),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3(
    OnboardingViewModel vm,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final rec = vm.recommendation;
    final targets = vm.previewTargets;
    final reasonText = rec.source == GoalRecommendationSource.inBody
        ? l10n.onboardingGoalReasonInBody(rec.metricValue.toStringAsFixed(1))
        : l10n.onboardingGoalReasonBmi(rec.metricValue.toStringAsFixed(1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.onboardingStep3Subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          color: colors.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_rounded, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.onboardingRecommendedBadge}: ${rec.goal.label(l10n)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(reasonText, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(
                        l10n.onboardingGoalOverrideNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...FitnessGoal.values.map((goal) {
          final isSelected = vm.selectedGoal == goal;
          final isRecommended = rec.goal == goal;
          return Card(
            margin: const EdgeInsetsDirectional.only(bottom: 10),
            color:
                isSelected ? colors.primaryContainer.withValues(alpha: 0.35) : null,
            child: RadioListTile<FitnessGoal>(
              value: goal,
              groupValue: vm.selectedGoal,
              onChanged: (g) {
                if (g != null) vm.setSelectedGoal(g);
              },
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      goal.label(l10n),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (isRecommended) ...[
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(
                        l10n.onboardingRecommendedBadge,
                        style: theme.textTheme.labelSmall,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ],
              ),
              subtitle: Text(goal.description(l10n)),
            ),
          );
        }),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.onboardingTargetsPreview,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  targets.isUsingInBodyBmr
                      ? l10n.onboardingBmrSourceInBody
                      : l10n.onboardingBmrSourceMifflin,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _TargetStatTile(
                      label: l10n.macroCalories,
                      value: '${targets.dailyCalories.round()}',
                      unit: l10n.commonKcal,
                      color: colors.primary,
                    ),
                    _TargetStatTile(
                      label: l10n.macroBmr,
                      value: '${targets.bmr.round()}',
                      unit: l10n.commonKcal,
                      color: colors.secondary,
                    ),
                    _TargetStatTile(
                      label: l10n.macroTdee,
                      value: '${targets.tdee.round()}',
                      unit: l10n.commonKcal,
                      color: colors.tertiary,
                    ),
                  ],
                ),
                const Divider(height: 22),
                Row(
                  children: [
                    _TargetStatTile(
                      label: l10n.macroProtein,
                      value: '${targets.proteinGrams.round()}',
                      unit: l10n.commonGrams,
                      color: AppTheme.proteinColor,
                    ),
                    _TargetStatTile(
                      label: l10n.macroCarbs,
                      value: '${targets.carbsGrams.round()}',
                      unit: l10n.commonGrams,
                      color: AppTheme.carbsColor,
                    ),
                    _TargetStatTile(
                      label: l10n.macroFats,
                      value: '${targets.fatsGrams.round()}',
                      unit: l10n.commonGrams,
                      color: AppTheme.fatsColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: vm.isSaving ? null : () => _finish(vm),
          child: vm.isSaving
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.onboardingFinish),
        ),
      ],
    );
  }
}

class _TargetStatTile extends StatelessWidget {
  const _TargetStatTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            '$label ($unit)',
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
