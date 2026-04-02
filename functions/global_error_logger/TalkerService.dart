import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:talker_flutter/talker_flutter.dart';
import '/app_state.dart';

/// ============================================================================
/// КОНФИГУРАЦИЯ - Telegram бот и доступы
/// ============================================================================
/// Токен Telegram бота для отправки ошибок
const String _telegramBotToken = 'YOUR_BOT_TOKEN_HERE';

/// Chat ID куда отправлять ошибки (группа/канал/личный чат)
const String _telegramChatId = 'YOUR_CHAT_ID_HERE';

/// Список user ID которым разрешён доступ к TalkerScreen
/// Добавляйте сюда UUID пользователей из вашей базы данных
const List<String> _allowedUserIds = [
  'user-uuid-1',
  'user-uuid-2',
];

/// ============================================================================
/// TalkerService - синглтон сервис логирования
/// ============================================================================
/// Предоставляет:
/// - Глобальный экземпляр Talker для логирования
/// - Автоматическую отправку критических ошибок в Telegram
/// - Доступ к TalkerScreen для разрешённых пользователей
/// ============================================================================
class TalkerService {
  /// Приватный конструктор для паттерна Singleton
  TalkerService._internal();

  /// Единственный экземпляр сервиса
  static final TalkerService _instance = TalkerService._internal();

  /// Фабричный конструктор возвращает единственный экземпляр
  factory TalkerService() => _instance;

  /// Экземпляр Talker - основной логгер
  late final Talker _talker;

  /// Геттер для доступа к Talker из любого места приложения
  Talker get talker => _talker;

  /// Флаг инициализации
  bool _isInitialized = false;

  /// ============================================================================
  /// Инициализация сервиса
  /// ============================================================================
  /// Вызывается один раз при старте приложения в main()
  /// Создаёт Talker с TelegramObserver для отправки ошибок
  /// ============================================================================
  void initialize() {
    if (_isInitialized) return;
    _isInitialized = true;

    /// Создаём observer для отправки ошибок в Telegram
    final telegramObserver = TelegramTalkerObserver();

    /// Инициализируем Talker с настройками
    _talker = TalkerFlutter.init(
      /// Observer для отправки ошибок в Telegram
      observer: telegramObserver,

      /// Настройки логирования
      settings: TalkerSettings(
        /// Включаем логирование в консоль
        enabled: true,

        /// Используем цветной вывод в консоль
        useConsoleLogs: true,

        /// Максимальное количество записей в истории
        maxHistoryItems: 1000,
      ),
    );

    /// Логируем успешную инициализацию
    _talker.info('TalkerService инициализирован');
  }

  /// ============================================================================
  /// Проверка доступа пользователя к TalkerScreen
  /// ============================================================================
  /// Возвращает true если текущий пользователь есть в списке _allowedUserIds
  /// ============================================================================
  bool hasAccess() {
    final currentUserId = FFAppState().user.id;
    return _allowedUserIds.contains(currentUserId);
  }

  /// ============================================================================
  /// Открыть TalkerScreen (экран логов)
  /// ============================================================================
  /// Проверяет права доступа и открывает экран если пользователь разрешён.
  /// Возвращает true если экран был открыт, false если доступ запрещён.
  /// ============================================================================
  bool openTalkerScreen(BuildContext context) {
    /// Проверяем права доступа
    if (!hasAccess()) {
      _talker.warning('Попытка доступа к TalkerScreen без прав');
      return false;
    }

    /// Открываем экран логов
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TalkerScreen(
          talker: _talker,

          /// Кастомизация темы экрана
          theme: TalkerScreenTheme(
            backgroundColor: Colors.grey[900]!,
            cardColor: Colors.grey[850] ?? Colors.grey[800]!,
            textColor: Colors.white,

            /// Цвета для разных типов логов
            logColors: {
              TalkerLogType.error.key: Colors.redAccent,
              TalkerLogType.critical.key: Colors.red,
              TalkerLogType.exception.key: Colors.deepOrange,
              TalkerLogType.warning.key: Colors.orange,
              TalkerLogType.info.key: Colors.blue,
              TalkerLogType.debug.key: Colors.grey,
              TalkerLogType.verbose.key: Colors.grey[600]!,
            },
          ),
        ),
      ),
    );

    _talker.info('TalkerScreen открыт');
    return true;
  }
}

/// ============================================================================
/// TelegramTalkerObserver - отправка ошибок в Telegram
/// ============================================================================
/// Observer который слушает все события Talker и отправляет
/// критические ошибки (exceptions) в Telegram бот.
/// ============================================================================
class TelegramTalkerObserver extends TalkerObserver {
  /// ============================================================================
  /// Обработка Exception (критических ошибок)
  /// ============================================================================
  /// Вызывается когда происходит exception в приложении.
  /// Отправляет подробную информацию в Telegram.
  /// ============================================================================
  @override
  void onException(TalkerException exception) {
    _sendToTelegram(
      type: 'EXCEPTION',
      message: exception.message ?? 'Нет сообщения',
      error: exception.exception?.toString() ?? 'Неизвестная ошибка',
      stackTrace: exception.stackTrace?.toString(),
    );
  }

  /// ============================================================================
  /// Обработка Error (ошибок Flutter)
  /// ============================================================================
  /// Вызывается при FlutterError и других критических ошибках.
  /// ============================================================================
  @override
  void onError(TalkerError err) {
    _sendToTelegram(
      type: 'ERROR',
      message: err.message ?? 'Нет сообщения',
      error: err.error?.toString() ?? 'Неизвестная ошибка',
      stackTrace: err.stackTrace?.toString(),
    );
  }

  /// ============================================================================
  /// Отправка сообщения в Telegram
  /// ============================================================================
  /// Формирует сообщение с информацией об ошибке и отправляет
  /// через Telegram Bot API.
  /// ============================================================================
  Future<void> _sendToTelegram({
    required String type,
    required String message,
    required String error,
    String? stackTrace,
  }) async {
    try {
      /// Получаем информацию о пользователе из состояния приложения
      final userId = FFAppState().user.id;
      final userName = FFAppState().user.name;
      final userEmail = FFAppState().user.email;

      /// Формируем текст сообщения
      /// Ограничиваем длину stackTrace чтобы не превысить лимит Telegram (4096 символов)
      final truncatedStackTrace = stackTrace != null && stackTrace.length > 1500
          ? '${stackTrace.substring(0, 1500)}...\n[обрезано]'
          : stackTrace;

      /// Экранируем специальные символы Markdown
      final safeError = _escapeMarkdown(error);
      final safeMessage = _escapeMarkdown(message);
      final safeName = _escapeMarkdown(userName.isNotEmpty ? userName : 'Неизвестно');
      final safeEmail = _escapeMarkdown(userEmail.isNotEmpty ? userEmail : 'Неизвестно');

      final text = '''
🚨 *$type* в MyApp

👤 *Пользователь:*
• ID: `$userId`
• Имя: $safeName
• Email: $safeEmail

❌ *Ошибка:*
$safeError

📝 *Сообщение:*
$safeMessage

📍 *Stack Trace:*
${truncatedStackTrace ?? 'Нет stacktrace'}

🕐 *Время:* ${DateTime.now().toIso8601String()}
''';

      /// URL Telegram Bot API
      final url = Uri.parse(
        'https://api.telegram.org/bot$_telegramBotToken/sendMessage',
      );

      /// Создаём клиент с таймаутом
      final client = http.Client();
      try {
        /// Отправляем POST запрос с таймаутом
        final response = await client
            .post(
              url,
              headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
              },
              body: {
                'chat_id': _telegramChatId,
                'text': text,
                'parse_mode': 'Markdown',
              },
            )
            .timeout(const Duration(seconds: 10));

        /// Логируем результат для отладки
        if (response.statusCode != 200) {
          print('Telegram API error: ${response.statusCode} - ${response.body}');
        } else {
          print('Telegram: сообщение отправлено успешно');
        }
      } finally {
        client.close();
      }
    } catch (e) {
      /// Если не удалось отправить в Telegram - логируем локально
      /// Не выбрасываем ошибку чтобы не создать бесконечный цикл
      print('Ошибка отправки в Telegram: $e');
    }
  }

  /// Экранирование специальных символов Markdown для Telegram
  String _escapeMarkdown(String text) {
    return text
        .replaceAll('_', '\\_')
        .replaceAll('*', '\\*')
        .replaceAll('[', '\\[')
        .replaceAll(']', '\\]')
        .replaceAll('`', '\\`');
  }
}

/// ============================================================================
/// Глобальные функции-хелперы для удобного логирования
/// ============================================================================

/// Логирование информационного сообщения
void logInfo(String message) => TalkerService().talker.info(message);

/// Логирование предупреждения
void logWarning(String message) => TalkerService().talker.warning(message);

/// Логирование ошибки (НЕ отправляется в Telegram)
void logError(String message) => TalkerService().talker.error(message);

/// Логирование и обработка exception (отправляется в Telegram)
void logException(Object exception, [StackTrace? stackTrace, String? message]) {
  TalkerService().talker.handle(exception, stackTrace, message);
}

/// Логирование debug сообщения
void logDebug(String message) => TalkerService().talker.debug(message);
