# 📚 Каталог кастомного кода (FlutterFlow)

Этот документ содержит перечень всех написанных нами кастомных функций, действий и виджетов. 

**Для ИИ-ассистента:** 
Перед тем как предлагать написать новый код (если пользователь описывает задачу), **обязательно сверяйся с этим списком**. Если нужный функционал уже есть или его можно легко адаптировать — предлагай использовать существующий код из этого файла!
Даже если ты работаешь с пользователем над ДРУГИМ проектом в ДРУГОЙ папке, все кастомные наработки для FlutterFlow **всегда и в обязательном порядке архивируются в этом реестре** (по абсолютному пути `f:\MyProjectInfo\FlutterFlow\CUSTOM_CODE_REGISTRY.md`) для формирования единой базы знаний.

---

## 🟢 Функции (Functions)

### 1. `thefirstLetterFunction`
* **Назначение:** Принимает слово/короткую фразу и возвращает её самую первую букву (в верхнем регистре / заглавной).
* **Входные данные:** `String? text` (слово/строка, может быть пустой или null).
* **Выходные данные:** `String?` (одна заглавная буква, либо null, если на вход поступила пустота).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\thefirstLetterFunction\`

### 2. `global_error_logger`
* **Назначение:** Singleton сервис на базе пакета `talker_flutter` для перехвата любых ошибок во всем приложении (как синхронных, так и асинхронных через `runZonedGuarded`) и автоматической отправки crash-логов в Telegram-чат. Включает UI экран логов, вызываемый тряской устройства (Shake Gesture).
* **Входные данные:** Нет (работает глобально; включает глобальные хелперы вроде `logInfo`, `logError`, `logException`).
* **Выходные данные:** Срабатывает как сервис в фоне.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\global_error_logger\`
<details>
<summary>Посмотреть код TalkerService.dart</summary>

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:talker_flutter/talker_flutter.dart';
import '/app_state.dart';

const String _telegramBotToken = 'YOUR_BOT_TOKEN_HERE';
const String _telegramChatId = 'YOUR_CHAT_ID_HERE';

const List<String> _allowedUserIds = [
  'user-uuid-1',
  'user-uuid-2',
];

class TalkerService {
  TalkerService._internal();
  static final TalkerService _instance = TalkerService._internal();
  factory TalkerService() => _instance;

  late final Talker _talker;
  Talker get talker => _talker;
  bool _isInitialized = false;

  void initialize() {
    if (_isInitialized) return;
    _isInitialized = true;

    final telegramObserver = TelegramTalkerObserver();
    _talker = TalkerFlutter.init(
      observer: telegramObserver,
      settings: TalkerSettings(
        enabled: true,
        useConsoleLogs: true,
        maxHistoryItems: 1000,
      ),
    );
    _talker.info('TalkerService инициализирован');
  }

  bool hasAccess() {
    final currentUserId = FFAppState().user.id;
    return _allowedUserIds.contains(currentUserId);
  }

  bool openTalkerScreen(BuildContext context) {
    if (!hasAccess()) {
      _talker.warning('Попытка доступа к TalkerScreen без прав');
      return false;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TalkerScreen(
          talker: _talker,
          theme: TalkerScreenTheme(
            backgroundColor: Colors.grey[900]!,
            cardColor: Colors.grey[850] ?? Colors.grey[800]!,
            textColor: Colors.white,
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

class TelegramTalkerObserver extends TalkerObserver {
  @override
  void onException(TalkerException exception) {
    _sendToTelegram(
      type: 'EXCEPTION',
      message: exception.message ?? 'Нет сообщения',
      error: exception.exception?.toString() ?? 'Неизвестная ошибка',
      stackTrace: exception.stackTrace?.toString(),
    );
  }

  @override
  void onError(TalkerError err) {
    _sendToTelegram(
      type: 'ERROR',
      message: err.message ?? 'Нет сообщения',
      error: err.error?.toString() ?? 'Неизвестная ошибка',
      stackTrace: err.stackTrace?.toString(),
    );
  }

  Future<void> _sendToTelegram({
    required String type,
    required String message,
    required String error,
    String? stackTrace,
  }) async {
    try {
      final userId = FFAppState().user.id;
      final userName = FFAppState().user.name;
      final userEmail = FFAppState().user.email;

      final truncatedStackTrace = stackTrace != null && stackTrace.length > 1500
          ? '${stackTrace.substring(0, 1500)}...\n[обрезано]'
          : stackTrace;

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

      final url = Uri.parse('https://api.telegram.org/bot$_telegramBotToken/sendMessage');
      final client = http.Client();
      try {
        final response = await client.post(
          url,
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          body: {
            'chat_id': _telegramChatId,
            'text': text,
            'parse_mode': 'Markdown',
          },
        ).timeout(const Duration(seconds: 10));
      } finally {
        client.close();
      }
    } catch (e) {
      print('Ошибка отправки в Telegram: $e');
    }
  }

  String _escapeMarkdown(String text) {
    return text
        .replaceAll('_', '\\_')
        .replaceAll('*', '\\*')
        .replaceAll('[', '\\[')
        .replaceAll(']', '\\]')
        .replaceAll('`', '\\`');
  }
}

void logInfo(String message) => TalkerService().talker.info(message);
void logWarning(String message) => TalkerService().talker.warning(message);
void logError(String message) => TalkerService().talker.error(message);
void logException(Object exception, [StackTrace? stackTrace, String? message]) {
  TalkerService().talker.handle(exception, stackTrace, message);
}
void logDebug(String message) => TalkerService().talker.debug(message);
```
</details>

### 3. `weather`
* **Назначение:** Кастомная функция, которая возвращает текущую погоду по местоположению пользователя, обращаясь к Google Weather API. Также использует Geocoding API для определения названия города.
* **Входные данные:** `String languege` (локализация, например "ru" или "en"). Требует наличие `FFAppState().googleWeatherApiKey`.
* **Выходные данные:** `Future<WeatherStruct>` (структура с полями `city`, `iconBaseUri`, `type` и `gradus`).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\weather\`
<details>
<summary>Посмотреть код weather.dart</summary>

```dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/app_state.dart';

Future<WeatherStruct> weather(String languege) async {
  final String lang = (languege.trim().isEmpty) ? 'en' : languege.trim();
  final String apiKey = FFAppState().googleWeatherApiKey;
  if (apiKey.trim().isEmpty) {
    throw Exception('weather: FFAppState().googleWeatherApiKey пуст.');
  }

  final LatLng userLocation = await getCurrentUserLocation(
    defaultLocation: const LatLng(37.4220, -122.0841),
  );
  final double lat = userLocation.latitude;
  final double lng = userLocation.longitude;

  final Uri weatherUri = Uri.https(
    'weather.googleapis.com',
    '/v1/currentConditions:lookup',
    <String, String>{
      'key': apiKey,
      'location.latitude': lat.toString(),
      'location.longitude': lng.toString(),
      'languageCode': lang,
      'unitsSystem': 'METRIC',
    },
  );

  final weatherResponse = await http.get(weatherUri);
  if (weatherResponse.statusCode != 200) {
    throw Exception('weather: ошибка Weather API');
  }

  final dynamic weatherJson = jsonDecode(weatherResponse.body);
  String conditionText = '';
  String conditionType = '';
  double temperatureC = 0.0;
  String iconBaseUriFull = '';

  try {
    final Map<String, dynamic> weatherCondition = 
        (weatherJson['weatherCondition'] as Map?)?.cast<String, dynamic>() ?? {};
    final Map<String, dynamic> descriptionObj = 
        (weatherCondition['description'] as Map?)?.cast<String, dynamic>() ?? {};
    
    conditionText = (descriptionObj['text'] as String?) ?? '';
    conditionType = (weatherCondition['type'] as String?) ?? '';

    final Map<String, dynamic> temperatureObj = 
        (weatherJson['temperature'] as Map?)?.cast<String, dynamic>() ?? {};
    
    final dynamic degreesRaw = temperatureObj['degrees'];
    if (degreesRaw is num) {
      temperatureC = degreesRaw.toDouble();
    } else if (degreesRaw is String) {
      temperatureC = double.tryParse(degreesRaw.trim()) ?? 0.0;
    }

    final String rawIconBaseUri = (weatherCondition['iconBaseUri'] as String?) ?? '';
    if (rawIconBaseUri.isNotEmpty) {
      if (rawIconBaseUri.endsWith('.png') || rawIconBaseUri.endsWith('.svg')) {
        iconBaseUriFull = rawIconBaseUri;
      } else {
        iconBaseUriFull = '$rawIconBaseUri.png';
      }
    }
  } catch (e) {
    throw Exception('weather: не удалось распарсить ответ Weather API');
  }

  String cityName = '';
  final Uri geocodeUri = Uri.https(
    'maps.googleapis.com',
    '/maps/api/geocode/json',
    <String, String>{
      'latlng': '$lat,$lng',
      'key': apiKey,
      'language': lang,
      'result_type': 'locality|postal_town|administrative_area_level_2|administrative_area_level_1',
    },
  );

  try {
    final http.Response geoResponse = await http.get(geocodeUri);
    if (geoResponse.statusCode == 200) {
      final dynamic geoJson = jsonDecode(geoResponse.body);
      final List<dynamic> results = (geoJson['results'] as List?) ?? [];
      if (results.isNotEmpty) {
        final Map<String, dynamic> first = results.first as Map<String, dynamic>;
        final List<dynamic> components = (first['address_components'] as List?) ?? [];
        String? localName;
        for (final dynamic component in components) {
          final List<dynamic> types = (component['types'] as List?) ?? [];
          if (types.contains('locality') || types.contains('postal_town')) {
            localName = component['long_name'] as String?;
            if (localName != null && localName.isNotEmpty) break;
          }
        }
        cityName = localName ?? (first['formatted_address'] as String? ?? '');
      }
    }
  } catch (e) {}

  if (cityName.isEmpty) {
    cityName = '${lat.toStringAsFixed(3)}, ${lng.toStringAsFixed(3)}';
  }

  return WeatherStruct(
    city: cityName,
    iconBaseUri: iconBaseUriFull,
    type: conditionText.isNotEmpty ? conditionText : conditionType,
    gradus: temperatureC,
  );
}
```
</details>

### 3. `getSizedUrl`
* **Назначение:** Дополнение к `uploadAllResizedVersions`. Автоматически преобразует URL изображения, заменяя суффикс (`_b` -> `_s` и т.д.) исходя из требуемой ширины в пикселях. Экономит трафик без дополнительных запросов к БД.
* **Входные данные:** `baseUrl` (String / ImagePath), `widthPx` (int).
* **Выходные данные:** `String` (Возвращать тип `ImagePath` во FlutterFlow).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\get_sized_url\`
<details>
<summary>Посмотреть код getSizedUrl.dart</summary>

```dart
// Смотри локально в файле functions/get_sized_url/getSizedUrl.dart
```
</details>

### 4. `fileformat`
* **Назначение:** Очищает URL-ссылку от query-параметров и возвращает "чистое" расширение файла. Удобно для создания условной видимости SVG-картинок.
* **Входные данные:** `file` (String).
* **Выходные данные:** `String` (например, "svg", "png").
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\fileformat\`
<details>
<summary>Посмотреть код fileformat.dart</summary>

```dart
// Смотри локально в файле functions/fileformat/fileformat.dart
```
</details>

### 5. `dateFromString`
* **Назначение:** Супер-парсер текста в дату. Конвертирует текстовые инпуты пользователя со всевозможными масками (например, `dd.mm.yyyy`, `dd/mm/yyyy`, `ddmmyyyy` или текст вроде "24 марта 1995") в стандартный класс `DateTime`.
* **Входные данные:** `value` (String), `time` (DateTime?).
* **Выходные данные:** `DateTime`. Если парсинг не удался, возвращает переданный `time` (или текущее время `DateTime.now()`).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\date_from_string\`
<details>
<summary>Посмотреть код dateFromString.dart</summary>

```dart
// Смотри локально в файле functions/date_from_string/dateFromString.dart
```
</details>

### 6. `timefromString`
* **Назначение:** Компаньон `dateFromString`. Парсит строку со временем (например, "8:30 PM", "20:00", "9") и "пришивает" эти часы и минуты к переданной в аргументе дате. Идеально для бронирования слотов времени с текстовых полей ввода.
* **Входные данные:** `value` (String), `date` (DateTime?).
* **Выходные данные:** `DateTime`. В случае провала возвращает `DateTime.now()`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\timefromstring\`
<details>
<summary>Посмотреть код timefromString.dart</summary>

```dart
// Смотри локально в файле functions/timefromstring/timefromString.dart
```
</details>

### 7. `totalsumm`
* **Назначение:** Агрегатор для вычисления общей суммы `double` значений в локальном списке (например, подсчет `App State` корзины, общей суммы цен или калорий). Альтернатива встроенной агрегации БД.
* **Входные данные:** `list` (List<double>?).
* **Выходные данные:** `double` (Сумма всех элементов массива или `0.00`, если список пуст).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\totalsumm\`
<details>
<summary>Посмотреть код totalsumm.dart</summary>

```dart
// Смотри локально в файле functions/totalsumm/totalsumm.dart
```
### 8. `contains`
* **Назначение:** Логическая проверка (Boolean), содержит ли переданный массив строк (`list`) искомую строку (`item`). Решает проблему с багами встроенных условий FlutterFlow при работе с Custom States и мульти-чекбоксами.
* **Входные данные:** `list` (List<String>?), `item` (String?).
* **Выходные данные:** `bool` (true/false).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\contains\`
<details>
<summary>Посмотреть код contains.dart</summary>

```dart
// Смотри локально в файле functions/contains/contains.dart
```

```dart
// Смотри локально в файле functions/get_correct_form/getCorrectFormFunction.dart
```
</details>

### 11. `checkDomain`
* **Назначение:** Анализирует переданный URL на наличие одного из 10 доменов (ключевых слов) и возвращает номер совпадения. Удобно для автоматического подставления иконок соцсетей (VK, Telegram, WhatsApp) в зависимости от введенной ссылки.
* **Входные данные:** `url` (String?) и `domen1` - `domen10` (String?).
* **Выходные данные:** `int?` (число от 1 до 10 при совпадении, либо 0).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\check_domain\`
<details>
<summary>Посмотреть код checkDomain.dart</summary>

```dart
// Смотри локально в файле functions/check_domain/checkDomain.dart
```
</details>

### 12. `outputNcharactersCustomFunction`
* **Назначение:** Усекает длинный текст до заданного лимита символов и добавляет `...` в конце. Защищает верстку карточек текстом (Text Ellipsis).
* **Входные данные:** `text` (String?), `n` (int?).
* **Выходные данные:** `String?` (Усеченная строка).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\output_n_characters\`
<details>
<summary>Посмотреть код outputNcharactersCustomFunction.dart</summary>

```dart
// Смотри локально в файле functions/output_n_characters/outputNcharactersCustomFunction.dart
```
</details>

### 13. `dividethenumberCustomFunction`
* **Назначение:** Форматирует цифровую/текстовую строку в паттерн вида "123-456-789" (вставка дефиса каждые 3 символа).
* **Входные данные:** `numberID` (String?).
* **Выходные данные:** `String?` (Отформатированная строка).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\divide_the_number\`
<details>
<summary>Посмотреть код dividethenumberCustomFunction.dart</summary>

```dart
// Смотри локально в файле functions/divide_the_number/dividethenumberCustomFunction.dart
```
</details>

### 14. `add1tothenumberNCustomFunction`
* **Назначение:** Добавляет +1 к числу и возвращает результат в виде строки. Идеально для показа "человеческой" нумерации в сгенерированных списках, так как в FlutterFlow индекс (Item in List -> Index in List) всегда начинается с 0.
* **Входные данные:** `n` (int?).
* **Выходные данные:** `String?` (Индекс + 1).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\add_1_to_number\`
<details>
<summary>Посмотреть код add1tothenumberNCustomFunction.dart</summary>

```dart
// Смотри локально в файле functions/add_1_to_number/add1tothenumberNCustomFunction.dart
```
</details>

### 15. `sumListCart`
* **Назначение:** Агрегатор для вычисления суммы целочисленных значений (int) из переданного списка. Альтернатива встроенной агрегации БД (работает со списком `List<int>`).
* **Входные данные:** `sumList` (List<int>?).
* **Выходные данные:** `int?` (Сумма всех элементов массива, либо 0, если пуст).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\functions\sum_list_cart\`
<details>
<summary>Посмотреть код sumListCart.dart</summary>

```dart
// Смотри локально в файле functions/sum_list_cart/sumListCart.dart
```
</details>

---

## 🟡 Действия (Actions)

### 1. `blockOrientationAction`
* **Назначение:** Автоматически и жестко блокирует ориентацию экрана телефона в стандартном вертикальном (книжном) положении. Полностью отключает переключение интерфейса в альбомный режим при повороте устройства.
* **Входные данные:** Нет аргументов.
* **Выходные данные:** `Future` (совершает асинхронный системный вызов `SystemChrome.setPreferredOrientations`).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\blockOrientationAction\`

### 2. `startFaceProof3Photos` (Face Proof / Liveness Verification)
* **Назначение:** Кастомная реализация верификации лица. Открывает на весь экран камеру и заставляет пользователя выполнить движения (прямо, лево, право, вверх, вниз) и моргнуть глазами (используя встроенную модель MediaPipe через WebView/HtmlElementView). В процессе делает снимки.
* **Фичи:** Кроссплатформенная реализация (`dart:html` для Web и `webview_flutter` для iOS/Android). Встроенная локализация UI элементов через параметры функции. Компоненты распределены на 3 файла для исключения ошибок сборки при компиляции под разные платформы (`dart.library.html`).
* **Входные данные:** Множество параметров типа `String?` для кастомизации текстов инструкций и ошибок (title, hint, step, btn тексты).
* **Выходные данные:** `Future<List<FFUploadedFile>?>` (список из 5 фотографий в виде байтов при успешной верификации, либо null при отмене).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\face_proof_verification\`
* *(Код не представлен в `details`, так как состоит из 3-х объемных файлов: `startFaceProof3Photos.dart`, `face_proof_platform_web.dart`, `face_proof_platform_io.dart`. Все они хранятся в папке действия.)*

### 3. `onReorder`
* **Назначение:** Обновляет индексы списка при перетаскивании. Работает в связке с `VibratingReorderableListView`.
* **Входные данные:** `oldIndex`, `newIndex`, `exercises` (`List<ExerciseStruct>`).
* **Выходные данные:** Обновленный список `List<ExerciseStruct>`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\on_reorder\`
<details>
<summary>Посмотреть код onReorder.dart</summary>

```dart
// Смотри локально в файле actions/on_reorder/onReorder.dart
```
</details>

### 4. `uploadPhoto`
* **Назначение:** Полностью переопределенная логика загрузки файлов/изображений в оперативную память. Умеет обрезать до нужных пропорций (`ratioStr`), ограничивать ширину (`maxWidth`) и конвертировать айфоновские форматы HEIC/HEIF на лету в PNG. Также генерирует blurHash для переданных файлов.
* **Входные данные:** `ratioStr` (`String?`), `maxWidth` (`double?`), `single` (`bool`), `iosNative` (`bool`).
* **Выходные данные:** `Future<List<FFUploadedFile>?>`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\upload_photo\`
<details>
<summary>Посмотреть код uploadPhoto.dart</summary>

```dart
// Смотри локально в файле actions/upload_photo/uploadPhoto.dart
```
</details>

### 5. `uploadAllResizedVersions`
* **Назначение:** Идеальное решение для Supabase Storage. Из одного файла `FFUploadedFile` генерирует 4 версии (`_s`, `_m`, `_l`, `_b`) и грузит все 4 в бакет. Экономит ваши деньги на скачивании файлов (засчет использования функции `getSizedUrl` на фронтенде).
* **Входные данные:** `original` (`FFUploadedFile`), `bucket` (`String`), `folder` (`String`).
* **Выходные данные:** Ссылка на оригинальный файл `_b.png`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\upload_all_resized_versions\`
<details>
<summary>Посмотреть код uploadAllResizedVersions.dart</summary>

```dart
// Смотри локально в файле actions/upload_all_resized_versions/uploadAllResizedVersions.dart
```
</details>

### 6. `clearNotificationsOnLifecycle`
* **Назначение:** Очищает все локальные и push-уведомления (шторка и бейдж на иконке) немедленно при вызове, а также вешает глобальный обсервер `AppLifecycleState.resumed` для автоматической очистки писем при каждом входе в приложение. Подходит для экрана Центр Уведомлений ("прочитать всё").
* **Входные данные:** Нет аргументов.
* **Выходные данные:** Нет.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\clear_notifications_on_lifecycle\`
<details>
<summary>Посмотреть код clearNotificationsOnLifecycle.dart</summary>

```dart
// Смотри локально в файле actions/clear_notifications_on_lifecycle/clearNotificationsOnLifecycle.dart
```
</details>

### 7. `updateUserPhoto`
* **Назначение:** Обновляет аватар (ссылку `photoURL`) непосредственно во встроенном объекте пользователя Firebase Authentication. Позволяет сэкономить деньги на БД (Supabase / Firestore), так как избавляет от необходимости вести отдельную таблицу пользователей `users` ради хранения URL.
* **Входные данные:** `newPhotoUrl` (String).
* **Выходные данные:** `Future<void>`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\update_user_photo\`
<details>
<summary>Посмотреть код updateUserPhoto.dart</summary>

```dart
// Смотри локально в файле actions/update_user_photo/updateUserPhoto.dart
```
</details>

### 8. `signInAnonymously`
* **Назначение:** Реализует анонимный вход (Guest Mode) через Supabase. Получает временный `UUID` и создает активную сессию без Email/пароля. Необходимо для сохранения пользовательских данных (корзины, избранного) до полноценной регистрации.
* **Входные данные:** Нет.
* **Выходные данные:** `Future<bool>` - возвращает `true` в случае успеха.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\sign_in_anonymously\`
<details>
<summary>Посмотреть код signInAnonymously.dart</summary>

```dart
// Смотри локально в файле actions/sign_in_anonymously/signInAnonymously.dart
```
</details>

### 9. `startLocationUpdates`
* **Назначение:** Запускает фоновый поток отслеживания геолокации. Постоянно обновляет координаты пользователя в Firebase Firestore (только если человек сдвинулся больше чем на 500 метров — настраиваемо). Идеально для приложений доставки (трекинг курьера).
* **Входные данные:** Нет аргументов.
* **Выходные данные:** `Future` (Асинхронно слушает GPS).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\start_location_updates\`
<details>
<summary>Посмотреть код startLocationUpdates.dart</summary>

```dart
// Смотри локально в файле actions/start_location_updates/startLocationUpdates.dart
```
</details>

### 10. `iDUsersCustomAction`
* **Назначение:** Генерирует уникальный 9-значный числовой ID пользователя (начинается не с 0). Альтернатива нечитаемым длинным системным UUID в качестве "Номера клиента".
* **Входные данные:** Нет.
* **Выходные данные:** `Future<int>` (сгенерированный ID).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\id_users_custom_action\`
<details>
<summary>Посмотреть код iDUsersCustomAction.dart</summary>

```dart
// Смотри локально в файле actions/id_users_custom_action/iDUsersCustomAction.dart
```
</details>

### 11. `generateCSVFile`
* **Назначение:** Собирает список объектов (Data Types) и формирует из них файл формата `.csv` и сохраняет его во внешнюю память телефона. Поддерживает Android/iOS (через `path_provider`). Не работает в Web.
* **Входные данные:** `qrCodes` (список Data Types).
* **Выходные данные:** `Future<void>`. Сохраняет файл в память.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\generate_csv_file\`
<details>
<summary>Посмотреть код generateCSVFile.dart</summary>

```dart
// Смотри локально в файле actions/generate_csv_file/generateCSVFile.dart
```
</details>

### 12. `deleteImagesFromStorage`
* **Назначение:** Полностью закрывает проблему захламления Firebase Storage. Принимает список обычных 'Download URLs' (откуда бы они ни были — фото профиля, карточки товара) и напрямую удаляет оригиналы из хранилища. Умный парсинг путей гарантирует удаление без привязки к жесткой структуре папок проекта.
* **Входные данные:** `imgUrlList` (List<String> обычных ссылок).
* **Выходные данные:** `Future<void>`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\delete_images_from_storage\`
<details>
<summary>Посмотреть код deleteImagesFromStorage.dart</summary>

```dart
// Смотри локально в файле actions/delete_images_from_storage/deleteImagesFromStorage.dart
```
</details>

### 13. `downloadQRCodeDataAsCSV`
* **Назначение:** Запрашивает системные `Permissions` на чтение/запись, вытягивает данные из `FFAppState` (сохраненные карточки/QR-коды), генерирует правильный `.csv` (с UTF-8 BOM форматом для Excel) и сохраняет его во внешнюю память смартфона. Зависит от пакетов `csv` и `permission_handler`.
* **Входные данные:** Нет (читает напрямую из AppState).
* **Выходные данные:** `Future<void>`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\download_qr_code_data_as_csv\`
<details>
<summary>Посмотреть код downloadQRCodeDataAsCSV.dart</summary>

```dart
// Смотри локально в файле actions/download_qr_code_data_as_csv/downloadQRCodeDataAsCSV.dart
```
</details>

### 14. `generateUniqueId`
* **Назначение:** Генерирует абсолютно уникальную строку UUID v4 (с помощью пакета `uuid`).
* **Входные данные:** Нет.
* **Выходные данные:** `Future<String>` (уникальный UUID).

### 15. `generateTimestampId`
* **Назначение:** Генерирует уникальную цифровую строку из комбинации миллисекунд текущего времени и случайного суффикса 1000-9999.
* **Выходные данные:** `Future<String>` (например: 17183012921008234).

### 16. `blockOrientationAction`
* **Назначение:** Глобально блокирует поворот экрана смартфона (через `SystemChrome`), оставляя только портретный режим (вертикально).
* **Выходные данные:** Ожидает выполнения (Future).

### 17. `downloadCollectionQRCodeCSVWeb` *(WEB ONLY)*
* **Назначение:** Экспортирует всю коллекцию Firestore `qr_codes` в формате `.csv` прямиком в загрузки браузера. **Важно:** Содержит импорт `dart:html` и работает исключительно в Web-сборках!
* **Выходные данные:** Загруженный файл `.csv`.

### 18. `downloadQRCodeImagesWeb` *(WEB ONLY)*
* **Назначение:** Циклом проходится по сохраненному массиву элементов в `FFAppState`, собирает ссылки и через `dart:html` триггерит скачивание картинок в браузер.
* **Выходные данные:** Пакетный старт скачивания файлов.

### 19. `generateAndSaveWiFiQRCode`
* **Назначение:** Архитектурно красивый экшен. Создает "невидимый" виджет QR-кода с данными для подключения к WiFi (учитывая типы безопасности WPA/WEP/NOPASS). Тайком рендерит его в PNG с `pixelRatio: 3.0` и сразу отправляет в **Firebase Storage**. 
* **Входные данные:** `context`, `ssid`, `password`, `typeWiFi`, `nameFile`, `userFolder`, `userDocRef`.
* **Выходные данные:** Вернет строку — `downloadUrl` загруженного фото в Firebase.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\generate_and_save_wifi_qr_code\`
<details>
<summary>Посмотреть код generateAndSaveWiFiQRCode.dart</summary>

```dart
// Смотри локально в файле actions/generate_and_save_wifi_qr_code/generateAndSaveWiFiQRCode.dart
```
</details>

### 20. `saveImagePDFAction`
* **Назначение:** Скачивает картинку по URL, масштабирует/кодирует без потери качества, заворачивает в одностраничный PDF и сохраняет на устройство (Поддержка iOS, Android через `file_saver`).
* **Зависимости:** `http`, `image`, `pdf`, `file_saver`, `path_provider`, `permission_handler`.

### 21. `saveImagePNGAction`
* **Назначение:** Скачивает картинку по URL, оптимизирует до max 2000px и сохраняет в родном `.png` формате на устройство пользователя.
* **Зависимости:** `http`, `image`, `file_saver`, `path_provider`, `permission_handler`.

### 22. `saveImageSVGAction`
* **Назначение:** Скачивает картинку по URL, кодирует в Base64 (PNG/JPG в зависимости от прозрачности) и сохраняет на устройство обернутым внутрь файла формата `.svg` (для специфичных требований).
* **Зависимости:** `http`, `image`, `file_saver`, `path_provider`, `permission_handler`.

---

### 23. `getPhoneOtp`
* **Назначение:** Отправляет запрос в Supabase Auth для инициализации входа по номеру телефона (SMS). Автоматически создает профиль пользователя, если он не существовал (`shouldCreateUser: true`).
* **Входные данные:** `phone` (String, в формате +7999... без пробелов).
* **Выходные данные:** `Future<void>`.
* **Зависимости:** Требует настроенной интеграции Supabase (`supabase_flutter`).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\get_phone_otp\`

### 24. `verifyPhoneOtp`
* **Назначение:** Верифицирует полученный по SMS OTP-код через Supabase Auth и открывает активную сессию (логинит пользователя). 
* **Входные данные:** `phone` (String), `token` (String? - сам код из SMS).
* **Выходные данные:** `Future<bool>` (true при успешном входе, false при ошибке или неверном коде).
* **Зависимости:** Требует настроенной интеграции Supabase (`supabase_flutter`).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\verify_phone_otp\`

### 25. `callStartBotVoting`
* **Назначение:** Асинхронно вызывает Firebase Cloud Function (`startBotVoting`) для симуляции накрутки голосов от лица ботов. Передает `questionId`.
* **Входные данные:** `questionId` (String).
* **Выходные данные:** `Future<String>` (Ответ функции сервера).
* **Зависимости:** `cloud_functions`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\call_start_bot_voting\`

### 26. `filterQuestionsByPopularityAndEndTime`
* **Назначение:** Составной фильтр коллекции `Question` (по популярности и сроку). Пытается использовать Composite Index Firestore, в случае его отсутствия — делает фоллбэк на фильтрацию в оперативной памяти (fallback mem filter).
* **Входные данные:** `n` (double?), `dateTime` (DateTime? — если null, берет текущее время).
* **Выходные данные:** `Future<List<QuestionRecord>>`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\filter_questions_by_popularity_and_end_time\`

### 27. `qrScannerAction`
* **Назначение:** Асинхронное Кастомное Действие (Action). В отличие от виджета `ScannerQrCode`, триггерит поверх всего интерфейса полноэкранную камеру-сканер (`Navigator.push`) и возвращает результат напрямую в Action Flow потоком. Содержит кнопки вкл/выкл вспышки и переворота камеры. Рекомендуется как замена стандартному Scan Barcode действию от FlutterFlow из-за более красивой рамки и отсутствия фризов.
* **Входные данные:** `context` (сработает автоматически без указания параметра FlutterFlow), `lineColor` (Color), `cancelButtonText` (String), `showFlashIcon` (bool).
* **Выходные данные:** `Future<String>` (Отсканированный код или пустая строка `''` в случае ошибки/отмены).
* **Зависимости:** `mobile_scanner`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\qr_scanner_action\`

### 28. `yandexAppMetricaAction`
* **Назначение:** Инициализация Yandex.AppMetrica SDK для аналитики событий в мобильном приложении. Активирует трекер с зашитым API-ключом и отправляет тестовый ивент первого запуска.
* **Входные данные:** Нет (API-ключ зашит в коде, при необходимости можно вынести в параметры).
* **Выходные данные:** `Future<void>`.
* **Зависимости:** `appmetrica_plugin`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\yandex_app_metrica_action\`

### 29. `sendAppMetricaEvent`
* **Назначение:** Дополняет процесс инициализации `yandexAppMetricaAction`. Используется внутри Action Chains для отправки любых динамических событий, таких как "Покупка завершена" или "Кнопка нажата", напрямую в аналитику Яндекса.
* **Входные данные:** `eventName` (String - название события для отправки).
* **Выходные данные:** `Future<void>`.
* **Зависимости:** `appmetrica_plugin`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\send_app_metrica_event\`

### 30. `checkingWiFi`
* **Назначение:** Кроссплатформенная асинхронная проверка текущего типа интернет-подключения устройства (игнорирует мобильный интернет (LTE/3G) и возвращает true только если включен и подключен модуль **WiFi**). 
* **Входные данные:** Нет.
* **Выходные данные:** `Future<bool>` - `true` (если WiFi подключен), `false` (при других типах сети или ошибках).
* **Зависимости:** `connectivity_plus`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\checking_wi_fi\`

### 31. `actionWIFIConnect`
* **Назначение:** Программное подключение к скрытой/открытой WiFi сети по переданным `ssid` и `password`. Работает кроссплатформенно (iOS / Android). Автоматически запрашивает у пользователя необходимые системные разрешения (`locationWhenInUse`), так как на Android доступ к списку сетей без геолокации запрещен. Содержит обработку всевозможных PlatformException c возвратом "человекопонятного" текста ошибки (пароль неверный, таймаут, сеть не найдена).
* **Входные данные:** `ssid` (String - имя сети), `password` (String - пароль от сети).
* **Выходные данные:** `Future<String>` (текстовый результат работы, например 'Wi-Fi сеть подключена' или текст ошибки для показа в Snackbar).
* **Зависимости:** `plugin_wifi_connect`, `permission_handler`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\action_wifi_connect\`

### 32. `generateFileInfoJson`
* **Назначение:** Принимает загруженный файл типа `FFUploadedFile` (имеющий `name` и `bytes`) и возвращает JSON-объект, содержащий полезную информацию об этом файле (`originalName`, `uniqueNameForUpload` со встроенным timestamp, чтобы не затереть файлы в Firebase Storage, `fileSizeFormatted`, `fileFormat`). Незаменимо для UI, где нужно показать красивую карточку файла.
* **Входные данные:** `inputFile` (FFUploadedFile - загруженный файл).
* **Выходные данные:** `Future<dynamic>` - JSON-ответ с содержимым файла.
* **Зависимости:** `path` (для извлечения расширений из `originalName`).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\generate_file_info_json\`

### 33. `selectGalleryPhotos`
* **Назначение:** Кастомная реализация выбора единичных/множественных изображений из галереи устройства с помощью пакета `file_picker` (позволяет обойти некоторые ограничения стандартного FlutterFlow Upload Action). Возвращает массив списка выбранных `FFUploadedFile` вместе с байтами. В случае отмены возвращает `null`.
* **Входные данные:** `allowMultiple` (bool - флаг, разрешающий выбор нескольких фото разом).
* **Выходные данные:** `Future<List<FFUploadedFile>?>` (список файлов с байтами или null).
* **Зависимости:** `file_picker`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\select_gallery_photos\`

### 34. `uploadFileToFirebaseExt`
* **Назначение:** Кастомная загрузка любого `FFUploadedFile` напрямую в Firebase Storage с полностью контролируемым путем. Иерархия строится автоматически: `users/{userId}/uploads/{folderName?}/{subFolderName?}/{fileName}`. Возвращает публичную ссылку на скачивание/просмотр загруженного файла. Отличная альтернатива стандартному "Upload Media" от FlutterFlow для сложных архитектур хранения.
* **Входные данные:** `file` (FFUploadedFile - загружаемый файл из памяти), `userId` (String), `folderName` (String?, необязательно), `subFolderName` (String?, необязательно).
* **Выходные данные:** `Future<String?>` (URL-ссылка загруженного файла).
* **Зависимости:** `firebase_storage`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\upload_file_to_firebase_ext\`

### 35. `uploadMultipleFilesToFirebase`
* **Назначение:** Кастомная пакетная загрузка нескольких `FFUploadedFile` (например, возвращенных из `selectGalleryPhotos`) напрямую в Firebase Storage в цикле. Также, как и в `uploadFileToFirebaseExt`, поддерживает кастомную иерархию папок по `userId`, `folderName` и `subFolderName`. Незаменимо для загрузки галереи фотографий за один Action-шаг.
* **Входные данные:** `files` (List<FFUploadedFile> - список файлов для загрузки), `userId` (String), `folderName` (String?, необязательно), `subFolderName` (String?, необязательно).
* **Выходные данные:** `Future<List<String>?>` (массив публичных URL-ссылок на загруженные медиа).
* **Зависимости:** `firebase_storage`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\upload_multiple_files_to_firebase\`

### 36. `onReorderSequenceFilterTab` (Модификация `onReorder`)
* **Назначение:** Полный аналог экшена `onReorder` (п.3), но с измененной типизацией: вместо `ExerciseStruct` он жестко типизирован на `SequenceFilterTabDTStruct`. Идеально подходит для изменения порядка пользовательских фильтров/вкладок с помощью виджетов `ReorderableListView`. *(Внимание, имя функции изменено с `onReorder` на `onReorderSequenceFilterTab`, чтобы избежать конфликта имен в проектах FlutterFlow).*
* **Входные данные:** `oldIndex` (int), `newIndex` (int), `list` (List<SequenceFilterTabDTStruct>).
* **Выходные данные:** `Future<List<SequenceFilterTabDTStruct>?>` (Новый отсортированный список).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\on_reorder_sequence_filter_tab\`

### 37. `combiningFileDTLists`
* **Назначение:** Асинхронное объединение двух списков с медиа-файлами (`FileDTStruct`). Действие безопасно обрабатывает случаи передачи обнуленных (null) параметров и возвращает единый совмещенный список для отображения/загрузки. 
* **Входные данные:** `listFile1` (List<FileDTStruct>?), `listFile2` (List<FileDTStruct>?).
* **Выходные данные:** `Future<List<FileDTStruct>?>` (Объединенный список).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\combining_file_dt_lists\`

### 38. `convertListImagePathToListString`
* **Назначение:** Конвертирует список системных путей или URL изображений (`ImagePath` во FlutterFlow на самом деле является строкой `String` под капотом, но FlutterFlow строго отличает их при передаче) в чистый список строк `List<String>`. Функция также очищает список от пустых (`.isEmpty`) путей.
* **Входные данные:** `listImgPath` (List<String>?).
* **Выходные данные:** `Future<List<String>?>` (Валидный список строк или null).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\convert_list_image_path_to_list_string\`

### 39. `combiningStringLists`
* **Назначение:** Асинхронное объединение (мердж) двух списков строковых значений (`List<String>`). Безопасно обрабатывает случаи передачи обнуленных (null) параметров и возвращает единый скомбинированный список (например, для слияния старых URL изображений профиля с новыми). Если оба списка пусты — вернёт `null`.
* **Входные данные:** `list1` (List<String>?), `list2` (List<String>?).
* **Выходные данные:** `Future<List<String>?>` (Объединенный список строк).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\combining_string_lists\`

### 40. `combiningImageLists`
* **Назначение:** Асинхронное объединение (мердж) двух списков медиа-карточек, типизированных структурой `ListIMGCardDataTypeStruct`. В отличие от `combiningFileDTLists`, этот экшен адаптирован под другой DataType, который, вероятно, используется для отрисовки карточек изображений с дополнительными метаданными.
* **Входные данные:** `list1` (List<ListIMGCardDataTypeStruct>?), `list2` (List<ListIMGCardDataTypeStruct>?).
* **Выходные данные:** `Future<List<ListIMGCardDataTypeStruct>?>` (Объединенный список).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\combining_image_lists\`

### 41. `mergingDataIntoFileDataType`
* **Назначение:** Асинхронное сопоставление (мердж) списка URL-строк со списком существующих объектов `FileDTStruct`. Это крайне полезно после загрузки нескольких файлов в Firebase Storage: мы берем метаданные (имена, размеры), которые были у файлов локально, и "сшиваем" их с полученными от Firebase публичными URL. Создает новые экземпляры объектов, сохраняя целостность данных.
* **Входные данные:** `listURLFileDT` (List<String>?), `listDateFileDT` (List<FileDTStruct>?).
* **Выходные данные:** `Future<List<FileDTStruct>?>` (Список дополненных объектов).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\merging_data_into_file_data_type\`

### 42. `mergingDataIntoListIMGCardDataType`
* **Назначение:** Асинхронное преобразование простого списка строк (URL/ImagePath) в список объектов `ListIMGCardDataTypeStruct`. Применяется для начальной инициализации галерей или превью-карточек, когда у нас есть только массив ссылок, и нам нужно быстро создать из него структуру данных, совместимую с соответствующим UI-виджетом.
* **Входные данные:** `listIMg` (List<String>?).
* **Выходные данные:** `Future<List<ListIMGCardDataTypeStruct>?>` (Список структурированных объектов для карточек).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\actions\merging_data_into_list_img_card_data_type\`

---

## ☁️ Облачные функции (Firebase Cloud Functions)

### 1. `startBotVoting`
* **Назначение:** Node.js серверная функция. Эмулирует равномерное голосование от лица ботов (`isBot == true`). Распределяет их голоса на весь временной интервал, избегая коллизий через использование транзакций Firebase `db.runTransaction()`.
* **Язык:** JavaScript (Node.js). Пакеты: `firebase-functions`, `firebase-admin`.
* **Настройки:** Увеличенный таймаут 540 сек. Память 256 МБ.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\cloud_functions\startBotVoting\`

### 2. `getUserDocument`
* **Назначение:** HTTP Cloud Function. Принимает `userRef` (путь к документу Firestore) и возвращает полные данные пользователя в формате JSON. Поддерживает CORS и может вызываться как через POST, так и через GET.
* **Язык:** JavaScript (Node.js). Пакет: `@google-cloud/firestore`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\cloud_functions\getUserDocument\`

---

## 🔴 База данных / Supabase (SQL & Backend)

### 1. `send_sms_aero`
* **Назначение:** PostgreSQL функция. Предназначена для использования в качестве Custom SMS Provider / Auth Hook внутри Supabase. Перехватывает payload с генерацией OTP (`hook_data`), извлекает `phone` и `otp`, и через расширение `pg_net/http` отправляет POST запрос на шлюз российского провайдера **SMS Aero**.
* **Зависимости:** В БД должно быть включено расширение `http`. Не забудьте обновить `email:api` на реальные ключи от SMS Aero.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\supabase_sql\send_sms_aero\send_sms_aero.sql`

---

## 🟣 Виджеты (Widgets)

### 1. `horizontal_calendar_widget`
* **Назначение:** Кастомный горизонтальный календарь ленточного типа с прокруткой. Показывает текущий месяц + по 15 буферных дней в обе стороны. Идеально подходит для планировщиков, дашбордов и расписаний.
* **Фичи:** Позволяет выбрать день (подсвечивает карточку другим цветом). Может отображать точку-индикатор под цифрой, если на день запланировано какое-то событие.
* **Параметры:** `selectedDate` (какая дата выбрана), `onDateSelected` (колбэк при нажатии на карточку с её датой), `daysWithData` (список дат, под которыми нарисовать точку). Гибкая настройка размеров и цветов в параметрах.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\horizontal_calendar_widget\`

### 2. `custom_date_picker`
* **Назначение:** Всплывающая нижняя панель (BottomSheet) для удобного выбора даты в приложении. Стилизован под "барабан" дат как в iOS (`CupertinoDatePicker`).
* **Фичи:** Включает 2 дополнительные полноразмерные кнопки быстрого шорткат-выбора над барабаном: "Сегодня" и "Вчера". При нажатии "Готово" или быстрых кнопок закрывается и возвращает день. Настроен на русскую локализацию.
* **Параметры:** `initialDate` (с какой даты барабан должен стартовать). Принимает размеры `width` / `height`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\custom_date_picker\`

### 3. `no_internet_banner`
* **Назначение:** Глобальный баннер отсутствия интернета, который отображается поверх всего приложения при потере интернет-соединения. Восстанавливается автоматически.
* **Фичи:** Баннер используется на уровне `MaterialApp.router` (в `main.dart`), не требуя изменений в каждой странице приложения. Учитывает `SafeArea` и не показывается, если `FFAppState.isOnline == false` (т.е. пользователь сам выбрал офлайн-режим). Включает в себя Singleton сервис `ConnectivityService`. Требует пакет `connectivity_plus`.
* **Параметры:** Отсутствуют (работает глобально).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\no_internet_banner\`
<details>
<summary>Посмотреть код ConnectivityService.dart + NoInternetBanner</summary>

```dart
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/app_state.dart';

class ConnectivityService {
  ConnectivityService._internal();
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();

  Stream<bool> get connectionStream => _connectionController.stream;
  bool _isConnected = true;
  bool get isConnected => _isConnected;
  bool _isInitialized = false;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      _isConnected = false;
      _connectionController.add(false);
    }
    _subscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
      onError: (error) {
        _isConnected = false;
        _connectionController.add(false);
      },
    );
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final wasConnected = _isConnected;
    _isConnected = results.any((result) => result != ConnectivityResult.none);
    if (wasConnected != _isConnected) {
      _connectionController.add(_isConnected);
    }
  }

  void dispose() {
    _subscription?.cancel();
    _connectionController.close();
  }
}

class NoInternetBanner extends StatelessWidget {
  const NoInternetBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final connectivityService = ConnectivityService();
    return Consumer<FFAppState>(
      builder: (context, appState, child) {
        if (!appState.isOnline) {
          return const SizedBox.shrink();
        }
        return StreamBuilder<bool>(
          stream: connectivityService.connectionStream,
          initialData: connectivityService.isConnected,
          builder: (context, snapshot) {
            final hasConnection = snapshot.data ?? true;
            if (hasConnection) {
              return const SizedBox.shrink();
            }
            return Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Material(
                  color: Colors.red.shade700,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.wifi_off, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text('Нет подключения к интернету',
                          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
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
```
</details>

### 4. `printable_text_widget` (AnimateCursorTextWidget)
* **Назначение:** Расширенный виджет для отображения текста с визуальным эффектом печатной машинки и стирания символов, дополненный мигающим курсором.
* **Фичи:** Поочерёдная печать строк из списка сменяющихся текстов, кастомизируемая скорость, настраиваемый цвет, толщина, позиционирование текста, размер шрифта и бесконечно повторяющийся автоповтор-цикл.
* **Параметры:** `textList`, `colorText`, `sizeText`, `speedText`, `fontWeight`, `nameFont`, `position` (L/C/R).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\printable_text_widget\`
<details>
<summary>Посмотреть код PrintableTextWidget.dart</summary>

```dart
// Смотри локально в файле widgets/printable_text_widget/PrintableTextWidget.dart
```
</details>

### 5. `vibrating_reorderable_list` (VibratingReorderableListView)
* **Назначение:** Кастомный `ReorderableListView`, который добавляет тактильную отдачу (HapticFeedback вибрация) при перетаскивании элементов (захват, перемещение, сброс).
* **Фичи:** Глобальный роутинг `PointerMoveEvent` для "трещотки" при движении пальцем, кастомный `proxyDecorator` (увеличение и тень перетаскиваемого элемента).
* **Параметры:** `items` (`List<ExerciseStruct>`), `onReorder`, `itemBuilder`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\vibrating_reorderable_list\`
<details>
<summary>Посмотреть код VibratingReorderableListView.dart</summary>

```dart
// Смотри локально в файле widgets/vibrating_reorderable_list/VibratingReorderableListView.dart
```
</details>

### 6. `scroll_to_widget` (ScrollToWidget)
* **Назначение:** Список видео-советов (одноколоночный), который автоматически прокручивается к конкретному элементу при обновлении переменной `selected` извне.
* **Фичи:** Реактивный скролл (`animateTo` к индексу), встроенные превью с YouTube (`youtube_player_iframe`), ленивая инициализация плееров (iframe) только по факту клика Play для экономии памяти, выделение выбранного элемента рамкой цвета primary.
* **Параметры:** `selected` (ID выбранного элемента, `int`), `listSupaRows` (`List<TipsRow>`). Требует DataType `TipsRow`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\scroll_to_widget\`
<details>
<summary>Посмотреть код ScrollToWidget.dart</summary>

```dart
// Смотри локально в файле widgets/scroll_to_widget/ScrollToWidget.dart
```
</details>

### 7. `page_view_img_widget` (PageViewIMGWidget)
* **Назначение:** Карусель (слайдер) изображений с автоматической цикличной прокруткой (каждые 5 сек). Отключен нативный свайп (для предотвращения конфликтов со скроллами на странице), вместо него невидимые тап-зоны по краям, как в Story.
* **Фичи:** Регулируемый радиус скругления, адаптивная верстка, изящные белые точки-индикаторы снизу (прячутся, если картинка всего одна).
* **Параметры:** `listImg` (List<String> URL), `borderRadius` (double).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\page_view_img_widget\`
<details>
<summary>Посмотреть код PageViewIMGWidget.dart</summary>

```dart
// Смотри локально в файле widgets/page_view_img_widget/PageViewIMGWidget.dart
```
</details>

### 8. `timer_widget_no_seconds` (TimerWidgetNoSeconds)
* **Назначение:** Таймер обратного отсчета для акций или аукционов, который показывает только часы и минуты (без бегущих секунд).
* **Фичи:** Абсолютно адаптивный текст (благодаря встроенному `FittedBox` внутри `IntrinsicWidth` — текст никогда не вылезет за пределы рамки `Container`). Защита от отрицательных значений (покажет `0`, если время вышло).
* **Параметры:** `dTend` (DateTime? точка отсчета), `colorTime` (Color?), `size` (base double?).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\timer_widget_no_seconds\`
<details>
<summary>Посмотреть код TimerWidgetNoSeconds.dart</summary>

```dart
// Смотри локально в файле widgets/timer_widget_no_seconds/TimerWidgetNoSeconds.dart
```
</details>

### 9. `qrcode_generator_with_frame` (QrcodeGeneratorWithFrame)
* **Назначение:** Тяжеловесный и невероятно мощный виджет-генератор маркетинговых QR-кодов. Позволяет генерировать QR-код (с логотипом по центру!), накладывать его на готовую SVG-рамку, инжектировать в SVG нужные цвета на лету (и даже градиенты), накладывать текстовые заголовки.
* **Скрытая фича:** Умеет делать высокоточный скриншот самого себя (рендеринг в PNG с x10 Device Pixel Ratio) и автоматически отгружать готовую карточку в **Firebase Storage/Firestore** при изменении флага `activated` на *true*.
* **Зависимости:** `pretty_qr_code`, `flutter_svg`, `flutter_cache_manager`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\qrcode_generator_with_frame\`
<details>
<summary>Посмотреть код QrcodeGeneratorWithFrame.dart</summary>

```dart
// Смотри локально в файле widgets/qrcode_generator_with_frame/QrcodeGeneratorWithFrame.dart
```
</details>

### 10. `container_punctir` (ContainerPunctir / ContainerPunctirImage)
* **Назначение:** Отрисовка прерывистой/пунктирной рамки для плейсхолдеров вроде "Загрузите фото". `ContainerPunctir` выводит тексты и левую иконку, `ContainerPunctirImage` может выводить уже загруженное изображение вместе с текстами поверх пунктира.
* **Фичи:** Пакетом `dotted_border` отрисовывается векторный пунктир с правильными скруглениями углов, в отличие от костыльных `Container` ухищрений. Дотошная настройка паддингов для элементов внутри. 
* **Параметры:** `radiusContainer`, `colorDottedBorder`, `widtthDottedBorder` и множество паддингов.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\container_punctir\`
<details>
<summary>Посмотреть код ContainerPunctir.dart</summary>

```dart
// Смотри локально в файле widgets/container_punctir/ContainerPunctir.dart
```
</details>

### 11. `printable_text_widget` (PrintableTextWidget)
* **Назначение:** Эффект "печатающегося текста" (Typewriter effect) с зацикленной сменой слов из списка. Печатает букву за буквой, ждет, стирает, переходит к следующему.
* **Фичи:** Каретка (курсор) мигает синхронно. Скорость задержки вычисляется математически (`500 - (speed * 4.5)`) от параметра скорости `speedText` 0-100. Жирность шрифта передается математически (1.0 - 9.0). Выравнивание L/C/R. Не требует сторонних пакетов.
* **Параметры:** `textList` (List<String>), `speedText`, `fontWeight`, `nameFont`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\printable_text_widget\`
<details>
<summary>Посмотреть код PrintableTextWidget.dart</summary>

```dart
// Смотри локально в файле widgets/printable_text_widget/PrintableTextWidget.dart
```
</details>

### 12. `timer_widget_with_seconds` (TimerWidgetWithSeconds)
* **Назначение:** Расширенная версия таймера (в добавление к `TimerWidgetNoSeconds`). Ведет отсчет с отображением секунд (00:00:00 -> 00:00 -> 00). Полностью адаптивный текст через `FittedBox`.
* **Входные данные:** `dTend` (целевое время DateTime), `colorTime`, `size`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\timer_widget_with_seconds\`

### 13. `container_blur_custom_widget` (ContainerBlurCustomWidget)
* **Назначение:** Реализация "матового стекла" (Glassmorphism). Размывает фон, находящийся под контейнером, сохраняя при этом текст внутри четким и хорошо читаемым. Компактно обтягивает текст за счет паддинга.
* **Зависимости:** `dart:ui` (`BackdropFilter`, `ImageFilter.blur`).
* **Входные данные:** `color` (используйте opacity < 1), `blur` (сила размытия), `text`, `radius`.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\container_blur_custom_widget\`

### 14. `transparent_swipe_detector` (TransparentSwipeDetector)
* **Назначение:** Прозрачный слой (`GestureDetector`), который отлавливает перемещения пальца "drag" по горизонтали. Крайне полезен для реализации кастомных каруселей или 3D вращений (через обновление глобального стейта).
* **Инструкция:** Виджет при свайпе пишет данные от -1.0 до 1.0 в переменную глобального состояния — **вам нужно создать `AppState` переменную `SwipePositionX`**.
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\transparent_swipe_detector\`

### 15. `scanner_qr_code` (ScannerQrCode)
* **Назначение:** Полноценный сканер QR и штрихкодов со встроенным интерфейсом и кнопкой "Фонарик". Показывает превью с камеры и при нахождении QR-кода возвращает результат назад (`Navigator.pop`).
* **Зависимости:** `mobile_scanner: ^6.0.3` (плюс необходимо добавить Camera permissions на Android/iOS).
* **Расположение:** `f:\MyProjectInfo\FlutterFlow\widgets\scanner_qr_code\`
<details>
<summary>Посмотреть код ScannerQrCode.dart</summary>

```dart
// Смотри локально в файле widgets/scanner_qr_code/ScannerQrCode.dart
```
</details>

---

## 📚 Инструкции и Мануалы

### 1. Подключение Yandex MapKit Lite
* **Назначение:** Пошаговый план по интеграции Яндекс Карт (Lite-версия) в FlutterFlow.
* **Фичи:** Включает в себя YAML-зависимости (включая кастомный `yandex_mapkit_lite_initializer` с GitHub), конфигурацию манифестов (Android) и делегатов (iOS) для инициализации ключей API и геолокации.
* **Расположение инструкции:** `f:\MyProjectInfo\FlutterFlow\instructions\yandex_mapkit_lite\описание.md`
