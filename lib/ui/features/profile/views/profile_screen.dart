import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../data/models/user_profile.dart';
import '../../../../data/repositories/profile_repository.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../view_models/profile_view_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => ProfileViewModel(ctx.read<ProfileRepository>()),
      child: const _ProfileBody(),
    );
  }
}

class _ProfileBody extends StatefulWidget {
  const _ProfileBody();

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _bodyFatCtrl = TextEditingController();
  final _muscleMassCtrl = TextEditingController();
  final _inBodyBmrCtrl = TextEditingController();

  Gender _gender = Gender.male;
  ActivityLevel _activityLevel = ActivityLevel.moderatelyActive;
  FitnessGoal _selectedGoal = FitnessGoal.maintain;
  String? _hydratedUid;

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

  void _hydrateFromProfile(UserProfile p) {
    if (_hydratedUid == p.uid) return;
    _hydratedUid = p.uid;
    _nameCtrl.text = p.name;
    _ageCtrl.text = p.age.toString();
    _heightCtrl.text = _fmt(p.heightCm);
    _weightCtrl.text = _fmt(p.weightKg);
    _bodyFatCtrl.text = p.bodyFatPercent != null ? _fmt(p.bodyFatPercent!) : '';
    _muscleMassCtrl.text =
        p.skeletalMuscleMassKg != null ? _fmt(p.skeletalMuscleMassKg!) : '';
    _inBodyBmrCtrl.text = p.inBodyBmr != null ? _fmt(p.inBodyBmr!) : '';
    _gender = p.gender;
    _activityLevel = p.activityLevel;
    _selectedGoal = p.selectedGoal;
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  double? _parseOptional(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }

  Future<void> _save(UserProfile existing) async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<ProfileViewModel>();
    final l10n = AppLocalizations.of(context)!;

    final result = await vm.saveUpdatedProfile(
      existing: existing,
      name: _nameCtrl.text,
      gender: _gender,
      age: int.parse(_ageCtrl.text.trim()),
      heightCm: double.parse(_heightCtrl.text.trim()),
      weightKg: double.parse(_weightCtrl.text.trim()),
      activityLevel: _activityLevel,
      selectedGoal: _selectedGoal,
      bodyFatPercent: _parseOptional(_bodyFatCtrl.text),
      skeletalMuscleMassKg: _parseOptional(_muscleMassCtrl.text),
      inBodyBmr: _parseOptional(_inBodyBmrCtrl.text),
    );

    if (!mounted) return;
    if (!result.success || result.updatedProfile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errGeneric)),
      );
      return;
    }

    final message = result.recommendedGoalChanged
        ? l10n.profileGoalRecalculatedNotice(
            result.updatedProfile!.recommendedGoal.label(l10n),
          )
        : l10n.profileUpdated;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _confirmSignOut() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.authSignOut),
        content: Text(l10n.profileSignOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.authSignOut),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AuthViewModel>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final localeProvider = context.watch<LocaleProvider>();
    final isSaving =
        context.select<ProfileViewModel, bool>((vm) => vm.isSaving);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final profile = authVm.profile;

    if (profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    _hydrateFromProfile(profile);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          IconButton(
            tooltip: l10n.authSignOut,
            icon: const Icon(Icons.logout_rounded),
            onPressed: _confirmSignOut,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 32),
          children: [
            // Computed Targets Summary Card
            Card(
              color: colors.primaryContainer.withValues(alpha: 0.35),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      profile.email,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile.isUsingInBodyBmr
                          ? l10n.onboardingBmrSourceInBody
                          : l10n.onboardingBmrSourceMifflin,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _StatPill(
                          label:
                              '${l10n.macroCalories}: ${profile.dailyCalorieTarget.round()} ${l10n.commonKcal}',
                          color: colors.primary,
                        ),
                        _StatPill(
                          label:
                              '${l10n.macroProtein}: ${profile.dailyProteinTargetG.round()}${l10n.commonGrams}',
                          color: AppTheme.proteinColor,
                        ),
                        _StatPill(
                          label:
                              '${l10n.macroCarbs}: ${profile.dailyCarbsTargetG.round()}${l10n.commonGrams}',
                          color: AppTheme.carbsColor,
                        ),
                        _StatPill(
                          label:
                              '${l10n.macroFats}: ${profile.dailyFatsTargetG.round()}${l10n.commonGrams}',
                          color: AppTheme.fatsColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Language & Theme Settings (persisted locally via SharedPreferences)
            Text(
              l10n.profileAppSettings,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.profileLanguage, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'en',
                          label: Text(l10n.profileLangEnglish),
                        ),
                        ButtonSegment(
                          value: 'ar',
                          label: Text(l10n.profileLangArabic),
                        ),
                      ],
                      selected: {localeProvider.locale.languageCode},
                      onSelectionChanged: (set) =>
                          localeProvider.setLocale(set.first),
                    ),
                    const SizedBox(height: 14),
                    Text(l10n.profileTheme, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text(l10n.profileThemeSystem),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text(l10n.profileThemeLight),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text(l10n.profileThemeDark),
                        ),
                      ],
                      selected: {localeProvider.themeMode},
                      onSelectionChanged: (set) =>
                          localeProvider.setThemeMode(set.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Body Measurements
            Text(
              l10n.profileBodyStats,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _nameCtrl,
              enabled: !isSaving,
              decoration: InputDecoration(labelText: l10n.fieldName),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.valRequiredField : null,
            ),
            const SizedBox(height: 12),
            SegmentedButton<Gender>(
              segments: [
                ButtonSegment(
                  value: Gender.male,
                  label: Text(Gender.male.label(l10n)),
                ),
                ButtonSegment(
                  value: Gender.female,
                  label: Text(Gender.female.label(l10n)),
                ),
              ],
              selected: {_gender},
              onSelectionChanged: (set) => setState(() => _gender = set.first),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ageCtrl,
                    enabled: !isSaving,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.fieldAge),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n < 10 || n > 120) {
                        return l10n.valAgeRange;
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _heightCtrl,
                    enabled: !isSaving,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l10n.fieldHeight),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').trim());
                      if (n == null || n < 80 || n > 250) {
                        return l10n.valHeightRange;
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _weightCtrl,
                    enabled: !isSaving,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l10n.fieldWeight),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').trim());
                      if (n == null || n < 25 || n > 300) {
                        return l10n.valWeightRange;
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ActivityLevel>(
              value: _activityLevel,
              decoration: InputDecoration(labelText: l10n.fieldActivityLevel),
              items: ActivityLevel.values
                  .map(
                    (a) => DropdownMenuItem(
                      value: a,
                      child: Text(a.label(l10n)),
                    ),
                  )
                  .toList(),
              onChanged: isSaving
                  ? null
                  : (v) {
                      if (v != null) setState(() => _activityLevel = v);
                    },
            ),
            const SizedBox(height: 18),

            // Optional InBody Measurements
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.profileInBodySection,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () {
                          _bodyFatCtrl.clear();
                          _muscleMassCtrl.clear();
                          _inBodyBmrCtrl.clear();
                        },
                  child: Text(l10n.profileClearInBody),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _bodyFatCtrl,
              enabled: !isSaving,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${l10n.fieldBodyFat} (${l10n.commonOptional})',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = double.tryParse(v.trim());
                if (n == null || n < 3 || n > 70) return l10n.valBodyFatRange;
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _muscleMassCtrl,
              enabled: !isSaving,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${l10n.fieldMuscleMass} (${l10n.commonOptional})',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = double.tryParse(v.trim());
                if (n == null || n < 5 || n > 120) {
                  return l10n.valMuscleMassRange;
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _inBodyBmrCtrl,
              enabled: !isSaving,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '${l10n.fieldBmr} (${l10n.commonOptional})',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = double.tryParse(v.trim());
                if (n == null || n < 500 || n > 5000) return l10n.valBmrRange;
                return null;
              },
            ),
            const SizedBox(height: 18),

            // Fitness Goal Selector (Shows recommended badge; never locks selectedGoal)
            Text(
              l10n.profileGoalSection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            ...FitnessGoal.values.map((goal) {
              final isRecommended = profile.recommendedGoal == goal;
              return Card(
                margin: const EdgeInsetsDirectional.only(bottom: 8),
                child: RadioListTile<FitnessGoal>(
                  value: goal,
                  groupValue: _selectedGoal,
                  onChanged: isSaving
                      ? null
                      : (g) {
                          if (g != null) setState(() => _selectedGoal = g);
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
            const SizedBox(height: 18),

            FilledButton(
              onPressed: isSaving ? null : () => _save(profile),
              child: isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.profileSaveChanges),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _confirmSignOut,
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.authSignOut),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
