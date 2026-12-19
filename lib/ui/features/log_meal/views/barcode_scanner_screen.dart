import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/meal_entry.dart';
import '../../../../data/repositories/meal_repository.dart';
import '../../auth/view_models/auth_view_model.dart';
import '../view_models/log_meal_view_model.dart';
import 'add_manual_meal_screen.dart';

class BarcodeScannerScreen extends StatelessWidget {
  const BarcodeScannerScreen({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => LogMealViewModel(ctx.read<MealRepository>()),
      child: _BarcodeScannerBody(initialDate: initialDate),
    );
  }
}

class _BarcodeScannerBody extends StatefulWidget {
  const _BarcodeScannerBody({this.initialDate});

  final DateTime? initialDate;

  @override
  State<_BarcodeScannerBody> createState() => _BarcodeScannerBodyState();
}

class _BarcodeScannerBodyState extends State<_BarcodeScannerBody> {
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _handledScan = false;
  late DateTime _targetDateTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final d = widget.initialDate ?? now;
    _targetDateTime = DateTime(d.year, d.month, d.day, now.hour, now.minute);
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handledScan) return;
    final code = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (code == null || code.isEmpty) return;

    _handledScan = true;
    await _scannerController.stop();
    if (!mounted) return;

    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid == null) return;

    final vm = context.read<LogMealViewModel>();
    final saved = await vm.scanBarcode(
      uid: uid,
      barcode: code,
      mealType: MealType.defaultForDateTime(_targetDateTime),
      dateTime: _targetDateTime,
    );

    if (!mounted) return;
    if (saved != null) {
      Navigator.of(context).pop(saved);
      return;
    }

    // Fallback to manual entry when product not found or offline
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.barcodeNotFound)),
    );
    await _openManualFallback(prefillName: code);
  }

  Future<void> _openManualFallback({String? prefillName}) async {
    final fallbackMeal = await context.push<MealEntry>(
      '/add-manual',
      extra: AddManualMealArgs(
        initialDate: _targetDateTime,
        initialFoodName: prefillName,
        startInManualFallback: true,
      ),
    );
    if (!mounted) return;
    if (fallbackMeal != null) {
      Navigator.of(context).pop(fallbackMeal);
    } else {
      _handledScan = false;
      await _scannerController.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isBusy = context.select<LogMealViewModel, bool>((vm) => vm.isBusy);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.barcodeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on_rounded),
            onPressed: () => _scannerController.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            errorBuilder: (context, error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.videocam_off_rounded, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        l10n.barcodePermissionDenied,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => _openManualFallback(),
                        child: Text(l10n.barcodeManualFallback),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // Framing overlay
          Center(
            child: Container(
              width: 260,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(
                  color: theme.colorScheme.primary,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          // Bottom guidance & fallback button
          PositionedDirectional(
            start: 20,
            end: 20,
            bottom: 28,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isBusy ? l10n.barcodeSearching : l10n.barcodeInstruction,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: isBusy ? null : () => _openManualFallback(),
                  icon: const Icon(Icons.edit_note_rounded),
                  label: Text(l10n.barcodeManualFallback),
                ),
              ],
            ),
          ),
          if (isBusy)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
