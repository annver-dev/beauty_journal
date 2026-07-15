import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:focus/data/datasources/local/app_database.dart';
import 'package:focus/features/app/di/app_dependencies.dart';
import 'package:focus/router/router.dart';
import 'package:focus/settings/data/theme_repository.dart';
import 'package:focus/uikit/themes/app_theme_data.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class App extends StatefulWidget {
  const App({super.key, required this.db, required this.prefs});

  final AppDatabase db;
  final SharedPreferences prefs;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [...AppDependencies.providers(widget.db, widget.prefs)],
      child: Consumer<ThemeRepository>(
        builder: (context, themeRepository, child) {
          return ValueListenableBuilder<ThemeMode>(
            valueListenable: themeRepository.themeModeListenable,
            builder: (context, themeMode, child) {
              return MaterialApp.router(
                title: 'Календарь бьюти-мастера: клиенты и доход',
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                ],
                supportedLocales: const [Locale('ru', 'RU')],

                debugShowCheckedModeBanner: false,
                theme: AppThemeData.lightTheme,
                darkTheme: AppThemeData.darkTheme,
                themeMode: themeMode,
                routerConfig: _appRouter.config(),
              );
            },
          );
        },
      ),
    );
  }
}
