import 'dart:ui' as ui;

import '/custom_code/actions/index.dart' as actions;
import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'auth/supabase_auth/supabase_user_provider.dart';
import 'auth/supabase_auth/auth_util.dart';

import '/backend/supabase/supabase.dart';
import '/backend/sqlite/sqlite_manager.dart';
import 'flutter_flow/flutter_flow_util.dart';
import 'flutter_flow/internationalization.dart';

/// Импорт сервиса отслеживания подключения к интернету
import '/custom_code/ConnectivityService.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;
  usePathUrlStrategy();

  final environmentValues = FFDevEnvironmentValues();
  await environmentValues.initialize();

  // Start initial custom actions code
  await actions.lockOrientation();
  // End initial custom actions code

  await SupaFlow.initialize();

  await SQLiteManager.initialize();

  /// ============================================================================
  /// Инициализация сервиса отслеживания подключения к интернету
  /// ============================================================================
  /// Важно вызвать до runApp(), чтобы сервис начал слушать изменения сети
  /// сразу при запуске приложения
  /// ============================================================================
  await ConnectivityService().initialize();

  final appState = FFAppState(); // Initialize FFAppState
  await appState.initializePersistedState();

  runApp(ChangeNotifierProvider(
    create: (context) => appState,
    child: MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

class MyAppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.system;
  late AppStateNotifier _appStateNotifier;
  late GoRouter _router;
  late Stream<BaseAuthUser> userStream;

  @override
  void initState() {
    super.initState();
    _appStateNotifier = AppStateNotifier.instance;
    _router = createRouter(_appStateNotifier);
    userStream = hoofMasterSupabaseUserStream()
      ..listen((user) {
        _appStateNotifier.update(user);
      });
    jwtTokenStream.listen((_) {});
    Future.delayed(
      Duration(milliseconds: 1000),
      () => _appStateNotifier.stopShowingSplashImage(),
    );
  }

  void setLocale(String language) {
    safeSetState(() => _locale = createLocale(language));
  }

  void setThemeMode(ThemeMode mode) => safeSetState(() {
        _themeMode = mode;
      });

  @override
  Widget build(BuildContext context) {
    /// ========================================================================
    /// Stack оборачивает MaterialApp.router для отображения баннера
    /// об отсутствии интернета поверх всего приложения
    /// ========================================================================
    /// Directionality нужен потому что Stack находится выше MaterialApp,
    /// и без него виджеты не знают направление текста (LTR/RTL)
    /// ========================================================================
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Stack(
        children: [
          /// Основное приложение
          MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'vetMaster',
            scrollBehavior: MyAppScrollBehavior(),
            localizationsDelegates: [
              FFLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              FallbackMaterialLocalizationDelegate(),
              FallbackCupertinoLocalizationDelegate(),
            ],
            locale: _locale,
            supportedLocales: const [
              Locale('ru'),
            ],
            theme: ThemeData(
              brightness: Brightness.light,
              useMaterial3: false,
            ),
            themeMode: _themeMode,
            routerConfig: _router,
          ),

          /// ====================================================================
          /// Баннер об отсутствии интернета
          /// ====================================================================
          /// NoInternetBanner сам отслеживает состояние сети через
          /// ConnectivityService и показывается только когда нет подключения.
          /// Positioned внутри NoInternetBanner размещает его внизу экрана.
          /// ====================================================================
          const NoInternetBanner(),
        ],
      ),
    );
  }
}
