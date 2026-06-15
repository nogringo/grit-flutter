import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/db/database.dart';
import 'core/notifications/notification_service.dart';
import 'core/providers.dart';
import 'core/theme/app_enums.dart';
import 'core/theme/theme_builder.dart';
import 'features/settings/settings_controller.dart';
import 'l10n/app_localizations.dart';
import 'router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const GritApp(),
    ),
  );
}

class GritApp extends ConsumerStatefulWidget {
  const GritApp({super.key});

  @override
  ConsumerState<GritApp> createState() => _GritAppState();
}

class _GritAppState extends ConsumerState<GritApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Honour the "starting page" preference for the initial location only.
    final startingPage = ref.read(settingsControllerProvider).startingPage;
    _router = createAppRouter(
      initialLocation: startingPage == AppSection.habits ? '/habits' : '/tasks',
    );

    // Set up notifications, then reschedule every reminder (the OS drops
    // scheduled notifications on reboot, so this re-arms them on launch).
    final notifications = ref.read(notificationServiceProvider);
    notifications.init().then((_) => notifications.reconcileAll());
  }

  ThemeMode _themeMode(AppTheme t) => switch (t) {
    AppTheme.system => ThemeMode.system,
    AppTheme.dark => ThemeMode.dark,
    AppTheme.light => ThemeMode.light,
  };

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        // When "use OS colors" is on and the platform provides a palette, use
        // it; otherwise fall back to the seed color + selected palette style.
        final useOsColors =
            settings.isMaterialYou &&
            lightDynamic != null &&
            darkDynamic != null;

        final lightTheme = ThemeBuilder.build(
          brightness: Brightness.light,
          seedColor: settings.seedColor,
          paletteStyle: settings.paletteStyle,
          font: settings.font,
          amoled: settings.isAmoled,
          dynamicScheme: useOsColors ? lightDynamic.harmonized() : null,
        );
        final darkTheme = ThemeBuilder.build(
          brightness: Brightness.dark,
          seedColor: settings.seedColor,
          paletteStyle: settings.paletteStyle,
          font: settings.font,
          amoled: settings.isAmoled,
          dynamicScheme: useOsColors ? darkDynamic.harmonized() : null,
        );

        return MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: settings.localeCode == null
              ? null
              : Locale(settings.localeCode!),
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: _themeMode(settings.appTheme),
          routerConfig: _router,
        );
      },
    );
  }
}
