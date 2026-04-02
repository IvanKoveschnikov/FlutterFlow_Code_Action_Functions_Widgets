import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/app_state.dart';

/// ============================================================================
/// ConnectivityService - синглтон-сервис для отслеживания состояния сети
/// ============================================================================
/// Этот сервис использует пакет connectivity_plus для мониторинга
/// подключения к интернету. Он предоставляет:
/// - Stream для подписки на изменения состояния сети
/// - Текущее состояние подключения через геттер isConnected
/// ============================================================================
class ConnectivityService {
  /// Приватный конструктор для реализации паттерна Singleton
  ConnectivityService._internal();

  /// Единственный экземпляр сервиса (Singleton)
  static final ConnectivityService _instance = ConnectivityService._internal();

  /// Фабричный конструктор возвращает единственный экземпляр
  factory ConnectivityService() => _instance;

  /// Экземпляр Connectivity из пакета connectivity_plus
  final Connectivity _connectivity = Connectivity();

  /// StreamController для трансляции изменений состояния сети
  /// broadcast() позволяет иметь несколько подписчиков
  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  /// Публичный Stream для подписки на изменения состояния сети
  Stream<bool> get connectionStream => _connectionController.stream;

  /// Текущее состояние подключения (true = есть интернет)
  bool _isConnected = true;

  /// Геттер для получения текущего состояния подключения
  bool get isConnected => _isConnected;

  /// Флаг инициализации, чтобы не инициализировать повторно
  bool _isInitialized = false;

  /// Подписка на изменения connectivity_plus
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// ============================================================================
  /// Инициализация сервиса
  /// ============================================================================
  /// Вызывается один раз при запуске приложения.
  /// Проверяет начальное состояние сети и подписывается на изменения.
  /// ============================================================================
  Future<void> initialize() async {
    /// Защита от повторной инициализации
    if (_isInitialized) return;
    _isInitialized = true;

    /// Проверяем начальное состояние сети
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      /// В случае ошибки считаем что сети нет
      _isConnected = false;
      _connectionController.add(false);
    }

    /// Подписываемся на изменения состояния сети
    _subscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
      onError: (error) {
        /// При ошибке в стриме считаем что сети нет
        _isConnected = false;
        _connectionController.add(false);
      },
    );
  }

  /// ============================================================================
  /// Обновление состояния подключения
  /// ============================================================================
  /// Вызывается при каждом изменении состояния сети.
  /// Параметр results - список текущих типов подключения.
  /// ConnectivityResult.none означает отсутствие подключения.
  /// ============================================================================
  void _updateConnectionStatus(List<ConnectivityResult> results) {
    /// Проверяем есть ли хоть одно активное подключение
    /// (WiFi, Mobile, Ethernet и т.д.)
    final wasConnected = _isConnected;
    _isConnected = results.any((result) => result != ConnectivityResult.none);

    /// Отправляем в стрим только если состояние изменилось
    /// Это предотвращает лишние перерисовки UI
    if (wasConnected != _isConnected) {
      _connectionController.add(_isConnected);
    }
  }

  /// ============================================================================
  /// Освобождение ресурсов
  /// ============================================================================
  /// Вызывается при закрытии приложения (обычно не требуется для синглтона)
  /// ============================================================================
  void dispose() {
    _subscription?.cancel();
    _connectionController.close();
  }
}

/// ============================================================================
/// NoInternetBanner - виджет баннера об отсутствии интернета
/// ============================================================================
/// Отображается внизу экрана когда нет подключения к сети.
/// Использует StreamBuilder для реактивного обновления UI.
///
/// ВАЖНО: Баннер показывается ТОЛЬКО если:
/// - Нет реального подключения к интернету (ConnectivityService)
/// - И пользователь НЕ перешёл в офлайн-режим (FFAppState.isOnline == true)
///
/// Если пользователь сам выбрал офлайн-режим (isOnline == false),
/// баннер НЕ показывается - пользователь знает что работает без сети.
/// ============================================================================
class NoInternetBanner extends StatelessWidget {
  const NoInternetBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    /// Получаем экземпляр сервиса (синглтон)
    final connectivityService = ConnectivityService();

    /// Consumer подписывается на изменения FFAppState
    /// и перестраивает виджет когда isOnline меняется
    return Consumer<FFAppState>(
      builder: (context, appState, child) {
        /// Если пользователь сам выбрал офлайн-режим - не показываем баннер
        /// Он знает что работает без интернета
        if (!appState.isOnline) {
          return const SizedBox.shrink();
        }

        /// Если пользователь в онлайн-режиме - проверяем реальное подключение
        return StreamBuilder<bool>(
          /// Подписываемся на стрим изменений состояния сети
          stream: connectivityService.connectionStream,

          /// Начальное значение берём из текущего состояния сервиса
          initialData: connectivityService.isConnected,

          builder: (context, snapshot) {
            /// Если есть интернет - ничего не показываем
            final hasConnection = snapshot.data ?? true;
            if (hasConnection) {
              return const SizedBox.shrink();
            }

            /// Если нет интернета - показываем баннер внизу экрана
            return Positioned(
              left: 0,
              right: 0,
              bottom: 0,

              /// SafeArea учитывает системные отступы (gesture bar на iPhone и т.д.)
              child: SafeArea(
                top: false,
                child: Material(
                  /// Красный фон для привлечения внимания
                  color: Colors.red.shade700,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        /// Иконка отсутствия WiFi
                        Icon(
                          Icons.wifi_off,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 8),

                        /// Текст сообщения
                        Text(
                          'Нет подключения к интернету',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
