import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../data/repositories/meal_repository.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../view_models/log_meal_view_model.dart';

class AddManualMealArgs {
  const AddManualMealArgs({
    this.initialDate,
    this.initialFoodName,
    this.startInManualFallback = false,
  });

  final DateTime? initialDate;
  final String? initialFoodName;
  final bool startInManualFallback;
}

class AddManualMealScreen extends StatelessWidget {
  const AddManualMealScreen({super.key, this.args});

  final AddManualMealArgs? args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => LogMealViewModel(ctx.read<MealRepository>()),
      child: _AddManualMealBody(args: args),
    );
  }
}

class _AddManualMealBody extends StatefulWidget {
  const _AddManualMealBody({this.args});

  final AddManualMealArgs? args;

  @override
  State<_AddManualMealBody> createState() => _AddManualMealBodyState();
}

class _AddManualMealBodyState extends State<_AddManualMealBody> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _foodNameCtrl;
  final _quantityCtrl = TextEditingController(text: '1');
  final _weightCtrl = TextEditingController(text: '100');
  final _caloriesCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController(text: '0');
  final _carbsCtrl = TextEditingController(text: '0');
  final _fatsCtrl = TextEditingController(text: '0');

  FoodUnit _selectedUnit = FoodUnit.serving;
  late MealType _selectedMealType;
  late DateTime _selectedDateTime;
  late bool _manualNutritionMode;
  bool _showFallbackBanner = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final baseDate = widget.args?.initialDate ?? now;
    _selectedDateTime = DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      now.hour,
      now.minute,
    );
    _selectedMealType = MealType.defaultForDateTime(_selectedDateTime);
    _foodNameCtrl = TextEditingController(
      text: widget.args?.initialFoodName ?? '',
    );
    _manualNutritionMode = widget.args?.startInManualFallback ?? false;
    _showFallbackBanner = widget.args?.startInManualFallback ?? false;
  }

  @override
  void dispose() {
    _foodNameCtrl.dispose();
    _quantityCtrl.dispose();
    _weightCtrl.dispose();
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (!mounted) return;

    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? _selectedDateTime.hour,
        pickedTime?.minute ?? _selectedDateTime.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) return;

    final vm = context.read<LogMealViewModel>();
    final l10n = AppLocalizations.of(context)!;
    final qty = double.parse(_quantityCtrl.text.trim());

    if (_manualNutritionMode) {
      final saved = await vm.saveDirectManualMeal(
        uid: uid,
        foodName: _foodNameCtrl.text,
        quantity: qty,
        unit: _selectedUnit,
        weightGrams: double.tryParse(_weightCtrl.text.trim()) ?? 100.0,
        calories: double.parse(_caloriesCtrl.text.trim()),
        proteinG: double.tryParse(_proteinCtrl.text.trim()) ?? 0.0,
        carbsG: double.tryParse(_carbsCtrl.text.trim()) ?? 0.0,
        fatsG: double.tryParse(_fatsCtrl.text.trim()) ?? 0.0,
        mealType: _selectedMealType,
        dateTime: _selectedDateTime,
      );
      if (!mounted) return;
      if (saved != null) {
        Navigator.of(context).pop(saved);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errGeneric)),
        );
      }
      return;
    }

    // Cloud Cache-Aside -> AI Text-to-Macros -> auto-save
    final saved = await vm.submitManualWithLookup(
      uid: uid,
      foodName: _foodNameCtrl.text,
      quantity: qty,
      unit: _selectedUnit,
      mealType: _selectedMealType,
      dateTime: _selectedDateTime,
    );

    if (!mounted) return;
    if (saved != null) {
      Navigator.of(context).pop(saved);
      return;
    }

    // Graceful fallback to manual nutrition entry on timeout, rate limit, or offline
    final errMsg = vm.lastError != null
        ? vm.localizedError(l10n, vm.lastError!)
        : l10n.errAiFailed;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errMsg)),
    );
    setState(() {
      _manualNutritionMode = true;
      _showFallbackBanner = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isBusy = context.select<LogMealViewModel, bool>((vm) => vm.isBusy);
    final localeName = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.logManualTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_showFallbackBanner) ...[
                  Card(
                    color: colors.errorContainer.withValues(alpha: 0.65),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: colors.onErrorContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.logManualFallbackBanner,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onErrorContainer,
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
                  controller: _foodNameCtrl,
                  enabled: !isBusy,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.logManualFoodLabel,
                    hintText: l10n.logManualFoodHint,
                    prefixIcon: const Icon(Icons.restaurant_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.valRequiredField
                      : null,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _quantityCtrl,
                        enabled: !isBusy,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.logManualQuantity,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return l10n.valRequiredField;
                          }
                          final n = double.tryParse(v.trim());
                          if (n == null) return l10n.valInvalidNumber;
                          if (n <= 0) return l10n.valPositiveNumber;
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<FoodUnit>(
                        value: _selectedUnit,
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
                                if (u != null) {
                                  setState(() => _selectedUnit = u);
                                }
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<MealType>(
                  value: _selectedMealType,
                  decoration: InputDecoration(
                    labelText: l10n.logManualMealType,
                    prefixIcon: const Icon(Icons.category_outlined),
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
                          if (m != null) setState(() => _selectedMealType = m);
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
                      DateFormat.yMMMd(localeName)
                          .add_jm()
                          .format(_selectedDateTime),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsetsDirectional.zero,
                  title: Text(l10n.logManualFallbackToggle),
                  value: _manualNutritionMode,
                  onChanged: isBusy
                      ? null
                      : (v) => setState(() => _manualNutritionMode = v),
                ),
                if (_manualNutritionMode) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _weightCtrl,
                          enabled: !isBusy,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.logManualWeightGrams,
                          ),
                          validator: (v) {
                            final n = double.tryParse((v ?? '').trim());
                            if (n == null || n <= 0) {
                              return l10n.valPositiveNumber;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _caloriesCtrl,
                          enabled: !isBusy,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText:
                                '${l10n.macroCalories} (${l10n.commonKcal})',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return l10n.valRequiredField;
                            }
                            final n = double.tryParse(v.trim());
                            if (n == null || n < 0) return l10n.valInvalidNumber;
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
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
                            labelText:
                                '${l10n.macroFats} (${l10n.commonGrams})',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: isBusy ? null : _submit,
                  icon: isBusy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _manualNutritionMode
                              ? Icons.save_rounded
                              : Icons.auto_awesome_rounded,
                        ),
                  label: Text(
                    _manualNutritionMode
                        ? l10n.logManualSaveDirect
                        : l10n.logManualEstimateAndSave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
