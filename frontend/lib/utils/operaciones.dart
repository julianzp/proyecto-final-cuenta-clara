import 'package:flutter/material.dart';

import '../services/api_cliente.dart';

// Ejecuta una operación contra el servidor y muestra el resultado en un
// SnackBar. Devuelve true si terminó bien.
Future<bool> ejecutarConAviso(
  BuildContext context,
  Future<void> Function() operacion, {
  String? exito,
}) async {
  // Se obtiene antes del await: después, la pantalla puede ya no existir.
  final avisos = ScaffoldMessenger.of(context);
  try {
    await operacion();
    if (exito != null) _mostrar(avisos, exito);
    return true;
  } on ApiExcepcion catch (error) {
    _mostrar(avisos, error.mensaje);
    return false;
  }
}

void _mostrar(ScaffoldMessengerState avisos, String mensaje) => avisos
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(mensaje)));
