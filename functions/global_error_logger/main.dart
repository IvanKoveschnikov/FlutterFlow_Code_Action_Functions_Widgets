import 'dart:async';
import 'dart:ui' as ui;

import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shake_gesture/shake_gesture.dart';

// Ваши импорты...
import '/app_state.dart';
import '/custom_code/TalkerService.dart';

void main() async {
  /// ============================================================================
  /// runZonedGuarded оборачивает всё приложение для перехвата
  /// асинхронных ошибок которые не ловятся через try-catch
  /// ============================================================================
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      /// ========================================================================
      /// Инициализация TalkerService - должен быть первым!
      /// ========================================================================
      /// Это позволяет логировать все последующие этапы инициализации
      /// и перехватывать ошибки с самого начала
      /// ========================================================================
      TalkerService().initialize();

      /// ========================================================================
      /// Настройка глобального обработчика ошибок Flutter
      /// ========================================================================
      /// FlutterError.onError перехватывает ошибки рендеринга,
      /// widget lifecycle и другие Flutter-специфичные ошибки
      /// ========================================================================
      FlutterError.onError = (FlutterErrorDetails details) {
        /// Логируем ошибку в Talker (будет отправлена в Telegram)
        TalkerService().talker.handle(
              details.exception,
              details.stack,
              'FlutterError: ${details.context?.toString() ?? "Нет контекста"}',
            );
      };

      // Ваша инициализация...
      // await YourService.initialize();

      final appState = FFAppState();
      await appState.initializePersistedState();

      /// Логируем успешный запуск приложения
      logInfo('Приложение успешно инициализировано');

      runApp(ChangeNotifierProvider(
        create: (context) => appState,
        child: MyApp(),
      ));
    },

    /// ========================================================================
    /// Обработчик асинхронных ошибок
    /// ========================================================================
    /// Перехватывает ошибки в Future, Stream, Timer и других
    /// асинхронных операциях которые не были обработаны
    /// ========================================================================
    (error, stackTrace) {
      /// Логируем ошибку в Talker (будет отправлена в Telegram)
      TalkerService().talker.handle(
            error,
            stackTrace,
            'Необработанная асинхронная ошибка',
          );
    },
  );
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

/// Кастомный ScrollBehavior для поддержки скроллинга стилусом на планшетах
class MyAppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,  // Поддержка стилуса для скролла
      };
}

class _MyAppState extends State<MyApp> {
  late GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Инициализация роутера (в реальном коде используется createRouter)
    _router = createRouter(AppStateNotifier.instance);
  }

  /// ============================================================================
  /// Обработчик жеста Shake (тряска телефона)
  /// ============================================================================
  /// Открывает TalkerScreen если у пользователя есть права доступа.
  ///
  /// ВАЖНО: Используем _router.routerDelegate.navigatorKey.currentContext
  /// для получения контекста, а НЕ отдельный Navigator с GlobalKey.
  /// Дополнительный Navigator блокирует доступ к GoRouter!
  /// ============================================================================
  void _onShake() {
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (context != null) {
      final opened = TalkerService().openTalkerScreen(context);
      if (!opened) {
        /// Если доступ запрещён - можно показать snackbar (опционально)
        logDebug('Shake detected, но доступ к TalkerScreen запрещён');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    /// ========================================================================
    /// ShakeGesture оборачивает приложение для открытия TalkerScreen
    /// при тряске телефона (только для разрешённых пользователей)
    /// ========================================================================
    return ShakeGesture(
      onShake: _onShake,
      child: MaterialApp.router(
        // Ваши настройки MaterialApp.router...
        scrollBehavior: MyAppScrollBehavior(),
        routerConfig: _router,

        /// ВАЖНО: НЕ используйте builder с дополнительным Navigator!
        /// Это заблокирует GoRouter и вызовет ошибку
        /// "No GoRouter found in context" в дочерних виджетах.
        ///
        /// ❌ НЕПРАВИЛЬНО:
        /// builder: (context, child) {
        ///   return Navigator(
        ///     key: _navigatorKey,
        ///     onGenerateRoute: (_) => MaterialPageRoute(
        ///       builder: (_) => child ?? const SizedBox.shrink(),
        ///     ),
        ///   );
        /// },
        ///
        /// ✅ ПРАВИЛЬНО: не использовать builder вообще,
        /// или использовать для других целей (например, баннер):
        /// builder: (context, child) {
        ///   return Stack(children: [child!, const NoInternetBanner()]);
        /// },
      ),
    );
  }
}
