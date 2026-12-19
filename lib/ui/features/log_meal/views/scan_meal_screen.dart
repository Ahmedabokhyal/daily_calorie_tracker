import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../data/models/meal_entry.dart';
import '../../../../data/repositories/meal_repository.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../view_models/log_meal_view_model.dart';
import 'add_manual_meal_screen.dart';

class ScanMealScreen extends StatelessWidget {
  const ScanMealScreen({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => LogMealViewModel(ctx.read<MealRepository>()),
      child: _ScanMealBody(initialDate: initialDate),
    );
  }
}

class _ScanMealBody extends StatefulWidget {
  const _ScanMealBody({this.initialDate});

  final DateTime? initialDate;

  @override
  State<_ScanMealBody> createState() => _ScanMealBodyState();
}

class _ScanMealBodyState extends State<_ScanMealBody> {
  final ImagePicker _picker = ImagePicker();
  late MealType _selectedMealType;
  late DateTime _targetDateTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final d = widget.initialDate ?? now;
    _targetDateTime = DateTime(d.year, d.month, d.day, now.hour, now.minute);
    _selectedMealType = MealType.defaultForDateTime(_targetDateTime);
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    final vm = context.read<LogMealViewModel>();
    if (vm.isBusy) return;

    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) return;

    final XFile? file = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 82,
    );
    if (file == null || !mounted) return;

    final bytes = await file.readAsBytes();
    final mimeType =
        file.path.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';

    final saved = await vm.scanMealPhoto(
      uid: uid,
      imageBytes: bytes,
      mimeType: mimeType,
      mealType: _selectedMealType,
      dateTime: _targetDateTime,
    );

    if (!mounted) return;
    if (saved != null) {
      Navigator.of(context).pop(saved);
      return;
    }

    // Graceful fallback to manual entry on AI error, timeout, or offline
    final l10n = AppLocalizations.of(context)!;
    final errMsg = vm.lastError != null
        ? vm.localizedError(l10n, vm.lastError!)
        : l10n.errAiFailed;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(errMsg)),
    );

    final fallbackMeal = await context.push<MealEntry>(
      '/add-manual',
      extra: AddManualMealArgs(
        initialDate: _targetDateTime,
        startInManualFallback: true,
      ),
    );
    if (fallbackMeal != null && mounted) {
      Navigator.of(context).pop(fallbackMeal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isBusy = context.select<LogMealViewModel, bool>((vm) => vm.isBusy);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanMealTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              const Spacer(),
              if (isBusy) ...[
                const Center(child: CircularProgressIndicator()),
                const SizedBox(height: 18),
                Text(
                  l10n.scanMealAnalyzing,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsetsDirectional.all(24),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.camera_enhance_rounded,
                    size: 72,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.scanMealSubtitle,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(),
              Card(
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 20,
                        color: colors.secondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.scanMealAiDisclaimer,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed:
                    isBusy ? null : () => _pickAndAnalyze(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_rounded),
                label: Text(l10n.scanMealCamera),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed:
                    isBusy ? null : () => _pickAndAnalyze(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.scanMealGallery),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
