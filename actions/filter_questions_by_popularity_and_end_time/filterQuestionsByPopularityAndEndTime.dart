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

Future<List<QuestionRecord>> filterQuestionsByPopularityAndEndTime(
  double? n,
  DateTime? dateTime,
) async {
  // Проверяем входные параметры и устанавливаем значения по умолчанию
  final double popularityThreshold = n ?? 0.0;
  
  // Используем переданную дату или текущее время
  final DateTime compareTime = dateTime ?? DateTime.now();

  print('Запуск фильтрации: popularityThreshold: $popularityThreshold | compareTime: $compareTime');

  try {
    // Пытаемся выполнить составной запрос (требует составного индекса в Firestore)
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('Question')
          .where('popularityCoefficient', isGreaterThan: popularityThreshold)
          .where('EndTime', isGreaterThan: compareTime)
          .get();

      final List<QuestionRecord> filteredQuestions = querySnapshot.docs
          .map((doc) => QuestionRecord.fromSnapshot(doc))
          .toList();

      print('Найдено документов после фильтрации: ${filteredQuestions.length}');
      return filteredQuestions;

    } catch (innerError) {
      print('Ошибка при составном запросе (вероятно отсутствует индекс): $innerError');
      print('Выполняем альтернативный подход с фильтрацией в памяти...');

      // Альтернативный подход: запрашиваем всё (осторожно с большими коллекциями!)
      // и фильтруем в памяти средствами Dart.
      final querySnapshot = await FirebaseFirestore.instance.collection('Question').get();

      final List<QuestionRecord> allQuestions = querySnapshot.docs
          .map((doc) => QuestionRecord.fromSnapshot(doc))
          .toList();

      final List<QuestionRecord> filteredQuestions = allQuestions
          .where((q) {
             final double p = q.popularityCoefficient ?? 0.0;
             final DateTime? et = q.endTime;
             return p > popularityThreshold && et != null && et.isAfter(compareTime);
          })
          .toList();

      print('Найдено документов при фильтрации в памяти: ${filteredQuestions.length}');
      return filteredQuestions;
    }
  } catch (e) {
    print('Критическая ошибка при фильтрации вопросов: $e');
    return [];
  }
}
