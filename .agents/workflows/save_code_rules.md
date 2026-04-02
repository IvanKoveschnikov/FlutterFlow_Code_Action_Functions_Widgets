---
description: Как правильно сохранять новый код (функции, действия, виджеты)
---

# Правила сохранения кода

Каждый раз, когда пользователь предоставляет код (для функции, действия или виджета) и указывает, куда его сохранить, необходимо строго следовать этому алгоритму:

1. **Определение места:** Убедиться, что названа одна из основных категорий (папок): `функции`, `действия` или `виджеты`.
2. **Создание папки:** Создать новую папку внутри выбранной категории. Название новой папки должно соответствовать названию/сути самого кода (например, `f:\MyProjectInfo\FlutterFlow\функции\calculate_sum`).
3. **Сохранение кода:** Сохранить весь предоставленный код в файл с соответствующим расширением (например, `.dart`) внутри этой новой папки.
4. **Создание файла с описанием:** Создать текстовый документ (например, `описание.md` или `README.md`) в этой же новой папке.
5. **Содержимое описания:** Файл с описанием должен обязательно содержать:
    * Что это за код и для чего он нужен.
    * Что делает этот код (подробный принцип работы).
6. **Обновление центрального каталога (ГЛОБАЛЬНОЕ ПРАВИЛО!):** Где бы мы ни находились, если мы пишем кастомный код для FlutterFlow — **ОБЯЗАТЕЛЬНО** добавлять запись о нем и **полностью дублировать его исходный код** (внутри тега `<details><summary>Посмотреть код</summary>...`) в наш глобальный мастер-каталог `f:\MyProjectInfo\FlutterFlow\CUSTOM_CODE_REGISTRY.md`. 
    * Если пользователь просит сохранить код еще и в текущий проект — сохраняем туда, куда он сказал. 
    * Если не просит — всегда сохраняем всё в мастер-папку `f:\MyProjectInfo\FlutterFlow\`.
    * Но запись в файл-реестр `f:\MyProjectInfo\FlutterFlow\CUSTOM_CODE_REGISTRY.md` должна попасть **БЕЗ ИСКЛЮЧЕНИЙ** (название, категория, параметры + сам код).
7. **Отчет:** Сообщить пользователю об успешном создании папки, сохранении кода, обновлении каталога и генерации описания.
8. **Комментарии на русском языке:** При создании или редактировании любого файла с кодом обязательно добавлять подробные комментарии на русском языке:
    * К каждому классу и виджету — что это такое и для чего нужен.
    * К каждому полю/переменной — что хранит и как используется.
    * К каждому методу/функции — что делает, какие принимает параметры и что возвращает.
    * К ключевым блокам UI (Column, Row, Container и т.д.) — краткое описание их назначения.
    * К нетривиальной логике — пояснение алгоритма и причина выбранного подхода.
8. **Обязательные импорты FlutterFlow:** Начало каждого создаваемого файла с кодом должно СТРОГО иметь следующую структуру, в зависимости от его типа:

**Для кастомных функций (функции):**
В кастомных функциях нет заблокированного блока импортов вида `// DO NOT REMOVE…`, как в виджетах. Все описание свойств функции генерируется как Dart-комментарии ( `///` ) строго перед её объявлением.
```dart
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/supabase/supabase.dart';
import '/auth/supabase_auth/auth_util.dart';

/// Описание функции
/// 
/// Дополнительное описание
String? yourFunctionName(String? arg) {
  /// MODIFY CODE ONLY BELOW THIS LINE
  
  return null;
  /// MODIFY CODE ONLY ABOVE THIS LINE
}
```

**Для кастомных виджетов (виджеты):**
```dart
// Automatic FlutterFlow imports
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Set your widget name, define your parameter, and then add the
// boilerplate code using the green button on the right!
```

**Для кастомных действий (действия) — SUPABASE:**
```dart
// Automatic FlutterFlow imports
import '/backend/supabase/supabase.dart'; // ВМЕСТО backend.dart
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions

import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:flutter/services.dart';

Future yourActionName() async {
  // Add your function code here!
}
```

**Для кастомных действий (действия) — FIREBASE:**
```dart
// Automatic FlutterFlow imports
import '/backend/backend.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// Set your action name, define your arguments and return parameter,
// and then add the boilerplate code using the green button on the right!
```
