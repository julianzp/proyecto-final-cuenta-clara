import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

// Error con un mensaje listo para mostrar al usuario.
class ApiExcepcion implements Exception {
  final String mensaje;
  final int? codigo; // Código HTTP; null si no hubo respuesta.

  const ApiExcepcion(this.mensaje, {this.codigo});

  @override
  String toString() => mensaje;
}

// Único lugar de la app que habla HTTP. Agrega el token, convierte JSON y
// traduce cualquier fallo a ApiExcepcion.
class ApiCliente {
  final http.Client _http;
  String? token;

  // Se llama cuando el servidor rechaza un token que ya teníamos.
  void Function()? alExpirarSesion;

  ApiCliente({http.Client? cliente}) : _http = cliente ?? http.Client();

  Future<dynamic> get(String ruta) => _enviar('GET', ruta);
  Future<dynamic> post(String ruta, Object cuerpo) =>
      _enviar('POST', ruta, cuerpo);
  Future<dynamic> put(String ruta, Object cuerpo) =>
      _enviar('PUT', ruta, cuerpo);
  Future<dynamic> patch(String ruta, Object cuerpo) =>
      _enviar('PATCH', ruta, cuerpo);
  Future<dynamic> delete(String ruta) => _enviar('DELETE', ruta);

  Future<dynamic> _enviar(String metodo, String ruta, [Object? cuerpo]) async {
    final tokenEnviado = token;
    final peticion = http.Request(metodo, Uri.parse('$urlApi$ruta'));
    if (tokenEnviado != null) {
      peticion.headers['Authorization'] = 'Bearer $tokenEnviado';
    }
    if (cuerpo != null) {
      peticion.headers['Content-Type'] = 'application/json';
      peticion.body = jsonEncode(cuerpo);
    }

    final http.Response respuesta;
    try {
      respuesta = await _http
          .send(peticion)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiExcepcion('El servidor tardó demasiado en responder');
    } on http.ClientException {
      throw const ApiExcepcion(
        'No se pudo conectar con el servidor. Revisa tu conexión',
      );
    }

    if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
      if (respuesta.body.isEmpty) return null;
      return jsonDecode(utf8.decode(respuesta.bodyBytes));
    }

    // Solo cierra la sesión si el token rechazado sigue siendo el actual.
    if (respuesta.statusCode == 401 &&
        tokenEnviado != null &&
        tokenEnviado == token) {
      alExpirarSesion?.call();
    }
    throw ApiExcepcion(_leerMensaje(respuesta), codigo: respuesta.statusCode);
  }

  String _leerMensaje(http.Response respuesta) {
    try {
      final json = jsonDecode(utf8.decode(respuesta.bodyBytes));
      return json['error']['mensaje'] as String;
    } catch (_) {
      return 'Ocurrió un error inesperado (${respuesta.statusCode})';
    }
  }
}
