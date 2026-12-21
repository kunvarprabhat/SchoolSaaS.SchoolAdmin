import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/routes/app_router.dart';

const _appConfig = AppConfig(
  appName: 'SchoolSaaS Admin',
  appTagline: 'Students, teachers, classes, fees, timetable & reports',
  allowedRoles: [AppRoles.admin, AppRoles.schoolAdmin, AppRoles.owner, AppRoles.schoolOwner, AppRoles.principal],
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.init();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appConfigProvider.overrideWithValue(_appConfig),
        appPrefixProvider.overrideWithValue('school_admin'),
      ],
      child: const SchoolSaaSRoleApp(),
    ),
  );
}

class SchoolSaaSRoleApp extends ConsumerWidget {
  const SchoolSaaSRoleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(appSettingsProvider).themeMode;
    return MaterialApp.router(
      title: _appConfig.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      locale: ref.watch(appLocaleProvider),
      theme: BrandTheme.light(kBrandColor),
      darkTheme: BrandTheme.dark(kBrandColor),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
      ],
      routerConfig: router,
    );
  }
}
