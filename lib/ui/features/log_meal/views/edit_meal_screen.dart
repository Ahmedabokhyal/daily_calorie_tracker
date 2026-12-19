import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/utils/nutrition_calculator.dart';
import '../../../../data/models/meal_entry.dart';
import '../../../../data/repositories/meal_repository.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../view_models/log_meal_view_model.dart';

/// Reusable Edit Meal Form supporting live recalculation when weight or
/// quantity changes (when baseline per-100g data is available) and deletion.
class EditMealScreen extends StatelessWidget {
  const EditMealScreen({super.key, required this.meal});

  final MealEntry meal;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => LogMealViewModel(ctx.read<MealRepository>()),
      child: _EditMealBody(meal: meal),
    );
  }
}

class _EditMealBody extends StatefulWidget {
  const _EditMealBody({required this.meal});

  final MealEntry meal;

  @override
  State<_EditMealBody> createState() => _EditMealBodyState();
}

class _EditMealBodyState extends State<_EditMealBody> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _quantityCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _caloriesCtrl;
  late final TextEditingController _proteinCtrl;
  late final TextEditingController _carbsCtrl;
  late final TextEditingController _fatsCtrl;

  late FoodUnit _unit;
  late MealType _mealType;
  late DateTime _dateTime;
  late double _gramsPerUnitRatio;
  bool _isUpdatingProgrammatically = false;

  @override
  void initState() {
    super.initState();
    final m = widget.meal;
    _nameCtrl = TextEditingController(text: m.foodName);
    _quantityCtrl = TextEditingController(text: _fmt(m.quantity));
    _weightCtrl = TextEditingController(text: _fmt(m.weightGrams));
    _caloriesCtrl = TextEditingController(text: _fmt(m.calories));
    _proteinCtrl = TextEditingController(text: _fmt(m.proteinG));
    _carbsCtrl = TextEditingController(text: _fmt(m.carbsG));
    _fatsCtrl = TextEditingController(text: _fmt(m.fatsG));

    _unit = m.unit;
    _mealType = m.mealType;
    _dateTime = m.dateTime;
    _gramsPerUnitRatio = m.quantity > 0 ? m.weightGrams / m.quantity : 100.0;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _quantityCtrl.dispose();
    _weightCtrl.dispose();
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatsCtrl.dispose();
    super.dispose();
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  void _onWeightChanged(String value) {
    if (_isUpdatingProgrammatically || !widget.meal.hasBasePer100g) return;
    final newWeight = double.tryParse(value.trim());
    if (newWeight == null || newWeight <= 0) return;

    _applyScaledMacros(newWeight);
  }

  void _onQuantityChanged(String value) {
    if (_isUpdatingProgrammatically || !widget.meal.hasBasePer100g) return;
    final newQty = double.tryParse(value.trim());
    if (newQty == null || newQty <= 0) return;

    final newWeight = _unit == FoodUnit.g
        ? newQty
        : _unit == FoodUnit.kg
            ? newQty * 1000.0
            : newQty * _gramsPerUnitRatio;

    _isUpdatingProgrammatically = true;
    _weightCtrl.text = _fmt(newWeight);
    _isUpdatingProgrammatically = false;

    _applyScaledMacros(newWeight);
  }

  void _applyScaledMacros(double weightGrams) {
    final m = widget.meal;
    if (!m.hasBasePer100g) return;
    final scaled = NutritionCalculator.scaleNutritionForWeight(
      weightGrams: weightGrams,
      caloriesPer100g: m.baseCaloriesPer100g!,
      proteinPer100g: m.baseProteinPer100g!,
      carbsPer100g: m.baseCarbsPer100g!,
      fatsPer100g: m.baseFatsPer100g!,
    );

    _isUpdatingProgrammatically = true;
    _caloriesCtrl.text = _fmt(scaled.calories);
    _proteinCtrl.text = _fmt(scaled.proteinG);
    _carbsCtrl.text = _fmt(scaled.carbsG);
    _fatsCtrl.text = _fmt(scaled.fatsG);
    _isUpdatingProgrammatically = false;
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (!mounted) return;

    setState(() {
      _dateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _dateTime.hour,
        pickedTime?.minute ?? _dateTime.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) return;

    final vm = context.read<LogMealViewModel>();
    final updated = widget.meal.copyWith(
      foodName: _nameCtrl.text.trim(),
      quantity: double.parse(_quantityCtrl.text.trim()),
      unit: _unit,
      weightGrams: double.parse(_weightCtrl.text.trim()),
      calories: double.parse(_caloriesCtrl.text.trim()),
      proteinG: double.parse(_proteinCtrl.text.trim()),
      carbsG: double.parse(_carbsCtrl.text.trim()),
      fatsG: double.parse(_fatsCtrl.text.trim()),
      mealType: _mealType,
      dateTime: _dateTime,
    );

    final ok = await vm.updateMeal(uid, updated);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.editMealUpdated)),
      );
      Navigator.of(context).pop(updated);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errGeneric)),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.editMealDeleteConfirmTitle),
        content: Text(l10n.editMealDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) return;

    final ok =
        await context.read<LogMealViewModel>().deleteMeal(uid, widget.meal.id);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isBusy = context.select<LogMealViewModel, bool>((vm) => vm.isBusy);
    final localeName = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editMealTitle),
        actions: [
          IconButton(
            tooltip: l10n.commonDelete,
            icon: Icon(Icons.delete_outline_rounded, color: colors.error),
            onPressed: isBusy ? null : _confirmDelete,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.meal.isAiEstimated) ...[
                  Card(
                    color: colors.secondaryContainer.withValues(alpha: 0.5),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: colors.onSecondaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.editMealAiBanner,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _nameCtrl,
                  enabled: !isBusy,
                  decoration: InputDecoration(
                    labelText: l10n.logManualFoodLabel,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.valRequiredField
                      : null,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantityCtrl,
                        enabled: !isBusy,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: _onQuantityChanged,
                        decoration: InputDecoration(
                          labelText: l10n.logManualQuantity,
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n <= 0) return l10n.valPositiveNumber;
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<FoodUnit>(
                        value: _unit,
                        decoration: InputDecoration(
                          labelText: l10n.logManualUnit,
                        ),
                        items: FoodUnit.values
                            .map(
                              (u) => DropdownMenuItem(
                                value: u,
                                child: Text(u.label(l10n)),
                              ),
                            )
                            .toList(),
                        onChanged: isBusy
                            ? null
                            : (u) {
                                if (u != null) setState(() => _unit = u);
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _weightCtrl,
                  enabled: !isBusy,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: _onWeightChanged,
                  decoration: InputDecoration(
                    labelText: l10n.logManualWeightGrams,
                    helperText: widget.meal.hasBasePer100g
                        ? l10n.editMealAutoScaleHint
                        : null,
                    helperMaxLines: 2,
                  ),
                  validator: (v) {
                    final n = double.tryParse((v ?? '').trim());
                    if (n == null || n <= 0) return l10n.valPositiveNumber;
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _caloriesCtrl,
                  enabled: !isBusy,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: '${l10n.macroCalories} (${l10n.commonKcal})',
                  ),
                  validator: (v) {
                    final n = double.tryParse((v ?? '').trim());
                    if (n == null || n < 0) return l10n.valInvalidNumber;
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _proteinCtrl,
                        enabled: !isBusy,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.macroProtein} (${l10n.commonGrams})',
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) return l10n.valInvalidNumber;
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _carbsCtrl,
                        enabled: !isBusy,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              '${l10n.macroCarbs} (${l10n.commonGrams})',
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) return l10n.valInvalidNumber;
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _fatsCtrl,
                        enabled: !isBusy,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: '${l10n.macroFats} (${l10n.commonGrams})',
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) return l10n.valInvalidNumber;
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<MealType>(
                  value: _mealType,
                  decoration: InputDecoration(
                    labelText: l10n.logManualMealType,
                  ),
                  items: MealType.values
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(m.label(l10n)),
                        ),
                      )
                      .toList(),
                  onChanged: isBusy
                      ? null
                      : (m) {
                          if (m != null) setState(() => _mealType = m);
                        },
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: isBusy ? null : _pickDateTime,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.logManualDateTime,
                      prefixIcon: const Icon(Icons.schedule_rounded),
                    ),
                    child: Text(
                      DateFormat.yMMMd(localeName).add_jm().format(_dateTime),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isBusy ? null : _save,
                  child: isBusy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.commonSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
