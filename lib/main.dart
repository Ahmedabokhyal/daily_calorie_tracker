import 'package:daily_calorie_tracker/l10n/generated/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/localization/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/meal_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/services/ai_nutrition_service.dart';
import 'data/services/auth_service.dart';
import 'data/services/barcode_food_service.dart';
import 'data/services/firestore_service.dart';
import 'data/services/preferences_service.dart';
import 'firebase_options.dart';
import 'ui/features/analytics/view_models/analytics_view_model.dart';
import 'ui/features/auth/view_models/auth_view_model.dart';
import 'ui/features/dashboard/view_models/dashboard_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final sharedPrefs = await SharedPreferences.getInstance();
  final preferencesService = PreferencesService(sharedPrefs);

  // Services
  final authService = AuthService();
  final firestoreService = FirestoreService()..configurePersistence();
  final aiNutritionService = AiNutritionService();
  final barcodeFoodService = BarcodeFoodService();

  // Repositories (strict MVVM: depend only on Services, never on other Repositories)
  final authRepository = AuthRepository(authService);
  final profileRepository = ProfileRepository(firestoreService);
  final mealRepository = MealRepository(
    firestoreService: firestoreService,
    aiNutritionService: aiNutritionService,
    barcodeFoodService: barcodeFoodService,
  );

  runApp(
    DailyCalorieTrackerApp(
      preferencesService: preferencesService,
      authRepository: authRepository,
      profileRepository: profileRepository,
      mealRepository: mealRepository,
    ),
  );
}

class DailyCalorieTrackerApp extends StatefulWidget {
  const DailyCalorieTrackerApp({
    super.key,
    required this.preferencesService,
    required this.authRepository,
    required this.profileRepository,
    required this.mealRepository,
  });

  final PreferencesService preferencesService;
  final AuthRepository authRepository;
  final ProfileRepository profileRepository;
  final MealRepository mealRepository;

  @override
  State<DailyCalorieTrackerApp> createState() => _DailyCalorieTrackerAppState();
}

class _DailyCalorieTrackerAppState extends State<DailyCalorieTrackerApp> {
  late final LocaleProvider _localeProvider;
  late final AuthViewModel _authViewModel;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _localeProvider = LocaleProvider(widget.preferencesService);
    _authViewModel = AuthViewModel(
      authRepository: widget.authRepository,
      profileRepository: widget.profileRepository,
    );
    _appRouter = AppRouter(_authViewModel);
  }

  @override
  void dispose() {
    _localeProvider.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: widget.authRepository),
        Provider<ProfileRepository>.value(value: widget.profileRepository),
        Provider<MealRepository>.value(value: widget.mealRepository),
        ChangeNotifierProvider<LocaleProvider>.value(value: _localeProvider),
        ChangeNotifierProvider<AuthViewModel>.value(value: _authViewModel),
        ChangeNotifierProxyProvider2<AuthViewModel, LocaleProvider,
            DashboardViewModel>(
          create: (ctx) => DashboardViewModel(ctx.read<MealRepository>()),
          update: (_, authVm, localeProvider, dashboardVm) {
            final vm = dashboardVm ?? DashboardViewModel(widget.mealRepository);
            vm.syncContext(
              uid: authVm.user?.uid,
              profile: authVm.profile,
              languageCode: localeProvider.locale.languageCode,
            );
            return vm;
          },
        ),
        ChangeNotifierProxyProvider<AuthViewModel, AnalyticsViewModel>(
          create: (ctx) => AnalyticsViewModel(ctx.read<MealRepository>()),
          update: (_, authVm, analyticsVm) {
            final vm = analyticsVm ?? AnalyticsViewModel(widget.mealRepository);
            vm.syncUser(
              uid: authVm.user?.uid,
              profile: authVm.profile,
            );
            return vm;
          },
        ),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, _) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (ctx) => AppLocalizations.of(ctx)!.appTitle,
            locale: localeProvider.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('ar'),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(localeProvider.locale),
            darkTheme: AppTheme.dark(localeProvider.locale),
            themeMode: localeProvider.themeMode,
            routerConfig: _appRouter.router,
          );
        },
      ),
    );
  }
}
