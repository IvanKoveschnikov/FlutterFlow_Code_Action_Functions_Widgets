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

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '/app_state.dart';

/// Запрашивает данные о погоде у Google Weather API и названия города Geocoding API
/// 
/// На основании текущего местоположения возвращает структуру погоды WeatherStruct
Future<WeatherStruct> weather(String languege) async {
  /// MODIFY CODE ONLY BELOW THIS LINE

  // 1. Язык (BCP-47)
  final String lang = (languege.trim().isEmpty) ? 'en' : languege.trim();

  // 2. Ключ Google (создай строковое поле FFAppState().googleWeatherApiKey)
  final String apiKey = FFAppState().googleWeatherApiKey;
  if (apiKey.trim().isEmpty) {
    throw Exception(
      'weather: FFAppState().googleWeatherApiKey пуст. Задай туда ключ Google Maps.',
    );
  }

  // 3. Текущее местоположение пользователя
  final LatLng userLocation = await getCurrentUserLocation(
    defaultLocation: const LatLng(37.4220, -122.0841),
  );
  final double lat = userLocation.latitude;
  final double lng = userLocation.longitude;

  // 4. Запрос в Google Weather API (currentConditions.lookup)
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

  http.Response weatherResponse;
  try {
    weatherResponse = await http.get(weatherUri);
  } catch (e, st) {
    debugPrint('❌ weather: HTTP-ошибка при запросе погоды: $e\n$st');
    rethrow;
  }

  if (weatherResponse.statusCode != 200) {
    debugPrint(
      '❌ weather: неверный статус Weather API: '
      'statusCode=${weatherResponse.statusCode}, body=${weatherResponse.body}',
    );
    throw Exception(
      'weather: ошибка Weather API (${weatherResponse.statusCode})',
    );
  }

  final dynamic weatherJson = jsonDecode(weatherResponse.body);
  if (weatherJson is! Map<String, dynamic>) {
    debugPrint('❌ weather: неожиданный формат ответа: ${weatherResponse.body}');
    throw Exception('weather: неожиданный формат ответа Weather API');
  }

  // 5. Парсим описание, тип, температуру и иконку
  String conditionText = '';
  String conditionType = '';
  double temperatureC = 0.0;
  String iconBaseUriFull = '';

  try {
    final Map<String, dynamic> weatherCondition =
        (weatherJson['weatherCondition'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{};
    final Map<String, dynamic> descriptionObj =
        (weatherCondition['description'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{};

    conditionText = (descriptionObj['text'] as String?) ?? '';
    conditionType = (weatherCondition['type'] as String?) ?? '';

    final Map<String, dynamic> temperatureObj =
        (weatherJson['temperature'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{};

    final dynamic degreesRaw = temperatureObj['degrees'];
    if (degreesRaw is num) {
      temperatureC = degreesRaw.toDouble();
    } else if (degreesRaw is String) {
      temperatureC = double.tryParse(degreesRaw.trim()) ?? 0.0;
    }

    // iconBaseUri без расширения -> добавим .png (лучше всего для FlutterFlow)
    final String rawIconBaseUri =
        (weatherCondition['iconBaseUri'] as String?) ?? '';
    if (rawIconBaseUri.isNotEmpty) {
      if (rawIconBaseUri.endsWith('.png') || rawIconBaseUri.endsWith('.svg')) {
        iconBaseUriFull = rawIconBaseUri;
      } else {
        iconBaseUriFull = '$rawIconBaseUri.png';
      }
    }
  } catch (e, st) {
    debugPrint('❌ weather: ошибка парсинга ответа Weather API: $e\n$st');
    throw Exception('weather: не удалось распарсить ответ Weather API');
  }

  // 6. Определяем город по координатам (Geocoding API)
  String cityName = '';
  final Uri geocodeUri = Uri.https(
    'maps.googleapis.com',
    '/maps/api/geocode/json',
    <String, String>{
      'latlng': '$lat,$lng',
      'key': apiKey,
      'language': lang,
      'result_type':
          'locality|postal_town|administrative_area_level_2|administrative_area_level_1',
    },
  );

  try {
    final http.Response geoResponse = await http.get(geocodeUri);
    if (geoResponse.statusCode == 200) {
      final dynamic geoJson = jsonDecode(geoResponse.body);
      if (geoJson is Map<String, dynamic>) {
        final List<dynamic> results =
            (geoJson['results'] as List?) ?? <dynamic>[];
        if (results.isNotEmpty) {
          final Map<String, dynamic> first =
              results.first as Map<String, dynamic>;
          final List<dynamic> components =
              (first['address_components'] as List?) ?? <dynamic>[];

          String? localName;

          for (final dynamic component in components) {
            if (component is! Map<String, dynamic>) continue;
            final List<dynamic> types =
                (component['types'] as List?) ?? <dynamic>[];
            if (types.contains('locality') ||
                types.contains('postal_town') ||
                types.contains('administrative_area_level_2') ||
                types.contains('administrative_area_level_1')) {
              localName = component['long_name'] as String?;
              if (localName != null && localName.isNotEmpty) {
                break;
              }
            }
          }

          cityName = localName ?? (first['formatted_address'] as String? ?? '');
        }
      }
    } else {
      debugPrint(
        '⚠️ weather: ошибка Geocoding API: '
        'status=${geoResponse.statusCode}, body=${geoResponse.body}',
      );
    }
  } catch (e, st) {
    debugPrint('⚠️ weather: исключение при запросе Geocoding API: $e\n$st');
  }

  if (cityName.isEmpty) {
    cityName = '${lat.toStringAsFixed(3)}, ${lng.toStringAsFixed(3)}';
  }

  // 7. Собираем WeatherStruct с новым полем iconBaseUri
  final WeatherStruct result = WeatherStruct(
    city: cityName,
    iconBaseUri: iconBaseUriFull,
    type: conditionText.isNotEmpty ? conditionText : conditionType,
    gradus: temperatureC,
  );

  return result;

  /// MODIFY CODE ONLY ABOVE THIS LINE
}
