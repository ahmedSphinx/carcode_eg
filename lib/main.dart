import 'package:carcode_eg/blocs/settings/settings_event.dart';
import 'package:carcode_eg/firebase_options.dart';
import 'package:carcode_eg/repositories/history_repository.dart';
import 'package:carcode_eg/repositories/settings_repository.dart';
import 'package:carcode_eg/services/app_bloc_observer.dart';
import 'package:carcode_eg/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'blocs/history/history_bloc.dart';
import 'blocs/settings/settings_bloc.dart';
import 'blocs/user/user_bloc.dart';
import 'core/constants/app_themes.dart';
import 'config/router.dart';
import 'blocs/app/app_bloc.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/vin/vin_bloc.dart';
import 'repositories/user_repository.dart';
import 'repositories/vin_repository.dart';
import 'services/firestore_service.dart';
import 'l10n/app_localizations.dart';

/*
https://vpic.nhtsa.dot.gov/api/Home/Index/?utm_source=chatgpt.com
https://github.com/Wal33D/nhtsa-vin-decoder/tree/main
flutterfire configure
 */
Future<void> main() async {
  // Ensure bindings and initialize Firebase before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Safe-guard: allow app to run without crash if Firebase config is missing in dev.
  }
  Bloc.observer = AppBlocObserver();

  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(CarCodeEGApp(sharedPreferences: sharedPreferences));
}

class CarCodeEGApp extends StatefulWidget {
  const CarCodeEGApp({super.key, required this.sharedPreferences});

  final SharedPreferences sharedPreferences;

  @override
  State<CarCodeEGApp> createState() => _CarCodeEGAppState();
}

class _CarCodeEGAppState extends State<CarCodeEGApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Create shared FirestoreService instance for dependency injection
    final firestoreService = FirestoreService();

    // Create shared SettingsService and SettingsRepository
    final settingsService = SettingsService(widget.sharedPreferences);
    final settingsRepository = SettingsRepository(settingsService: settingsService);

    return MultiBlocProvider(
      providers: [
        BlocProvider<AppBloc>(
          create: (_) => AppBloc(settingsRepository: settingsRepository)..add(const AppStarted()),
        ),
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc()..add(const AuthStarted()),
        ),
        BlocProvider<HistoryBloc>(
          create: (_) => HistoryBloc(
            repository: HistoryRepository(firestoreService: firestoreService),
          ),
        ),
        BlocProvider<UserBloc>(
          create: (_) => UserBloc(
            repository: UserRepository(firestoreService: firestoreService),
          ),
        ),
        BlocProvider<VinBloc>(
          create: (_) => VinBloc(repository: VinRepository()),
        ),
        BlocProvider<SettingsBloc>(
          create: (_) => SettingsBloc(
            repository: settingsRepository,
          )..add(const SettingsLoadRequested()),
        ),
      ],
      child: BlocBuilder<AppBloc, AppState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: 'CarCode EG',
            debugShowCheckedModeBanner: false,
            // Arabic-first (RTL) from AppBloc; user can switch in Settings.
            locale: state.locale,
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,

              GlobalWidgetsLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppThemes.light(),
            darkTheme: AppThemes.dark(),
            themeMode: state.themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
