import 'package:flutter/foundation.dart';

// Dirección de la API. Se puede cambiar al ejecutar, sin tocar el código:
//   flutter run --dart-define=API_URL=http://192.168.1.10:3000/api
const _urlDefinida = String.fromEnvironment('API_URL');

String get urlApi {
  if (_urlDefinida.isNotEmpty) return _urlDefinida;
  // En el emulador de Android, "localhost" es el propio emulador;
  // 10.0.2.2 es el computador donde corre el backend.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000/api';
  }
  return 'http://localhost:3000/api';
}
