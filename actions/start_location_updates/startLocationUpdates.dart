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

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

Future startLocationUpdates() async {
  // 1. Проверяем, включена ли опция отслеживания
  // ВНИМАНИЕ: Раскомментируйте код ниже и замените 'PositionUser.courier' на вашу переменную AppState
  /* 
  if (!FFAppState().PositionUser.courier) return;
  */

  // 2. Проверяем разрешения на геолокацию
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return; // Разрешение не выдано
    }
  }

  // 3. Получаем авторизованного пользователя
  auth.User? user = auth.FirebaseAuth.instance.currentUser;
  if (user == null) return;

  // 4. Ищем или создаем документ пользователя в базе
  // ВНИМАНИЕ: Раскомментируйте и используйте свой путь к коллекции вместо дефолтного
  /*
  DocumentReference? companyRef = FFAppState().User.company;
  if (companyRef == null) return;
  String companyId = companyRef.id;
  
  CollectionReference couriersRef = FirebaseFirestore.instance
      .collection('companies')
      .doc(companyId)
      .collection('couriers');
  */

  CollectionReference couriersRef =
      FirebaseFirestore.instance.collection('users');

  // Ищем документ курьера по idUser
  QuerySnapshot querySnapshot =
      await couriersRef.where('idUser', isEqualTo: user.uid).limit(1).get();

  DocumentReference courierDoc;
  if (querySnapshot.docs.isNotEmpty) {
    // Если документ найден, используем его
    courierDoc = querySnapshot.docs.first.reference;
  } else {
    // Если документ не найден, создаем новый
    courierDoc = couriersRef.doc();
    await courierDoc.set({
      'idUser': user.uid,
      'latitude': null,
      'longitude': null,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // 5. Запускаем поток обновления местоположения
  Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 500, // Обновление только при изменении дистанции на 500 м
    ),
  ).listen((Position position) {
    List<double> newLocation = [position.latitude, position.longitude];

    // Проверяем, изменилась ли локация (расчет погрешности GPS)
    // ВНИМАНИЕ: Для использования этого блока в AppState должна быть создана переменная List<double> lastLocation
    /*
    if (FFAppState().lastLocation.isEmpty ||
        (FFAppState().lastLocation[0] - newLocation[0]).abs() > 0.0001 ||
        (FFAppState().lastLocation[1] - newLocation[1]).abs() > 0.0001) {
      // Обновляем Firestore
      courierDoc.set({
        'latitude': position.latitude,
        'longitude': position.longitude,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Обновляем локальное состояние
      FFAppState().lastLocation = newLocation;
    }
    */

    // Дефолтное обновление (просто записывает в БД, если предыдущий блок закомментирован)
    courierDoc.set({
      'latitude': position.latitude,
      'longitude': position.longitude,
      'timestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  });
}
