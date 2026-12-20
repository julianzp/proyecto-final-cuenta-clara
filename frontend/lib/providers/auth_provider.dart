import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import '../services/api_cliente.dart';
import '../services/auth_servicio.dart';
import '../services/sesion_almacen.dart';

enum EstadoSesion { verificando, sinConexion, cerrada, iniciada }

// Estado global de la sesión. app.dart lo escucha para decidir si muestra
// el login o la pantalla principal.
class AuthProvider extends ChangeNotifier {
  final ApiCliente _api;
  final AuthServicio _servicio;
  final SesionAlmacen _almacen;

  EstadoSesion _estado = EstadoSesion.verificando;
  Usuario? _usuario;

  AuthProvider(this._api, this._servicio, this._almacen) {
    _api.alExpirarSesion = cerrarSesion;
  }

  EstadoSesion get estado => _estado;
  Usuario? get usuario => _usuario;

  // Al abrir la app: si hay un token guardado, comprueba que siga vigente.
  Future<void> restaurarSesion() async {
    _cambiar(EstadoSesion.verificando);
    try {
      _api.token = await _almacen.leer();
      if (_api.token == null) return _cambiar(EstadoSesion.cerrada);
      _usuario = await _servicio.obtenerPerfil();
      _cambiar(EstadoSesion.iniciada);
    } on ApiExcepcion catch (error) {
      // Con 401 el ApiCliente ya cerró la sesión. En otro caso se conserva
      // el token para poder reintentar.
      if (error.codigo != 401) _cambiar(EstadoSesion.sinConexion);
    } catch (_) {
      // El almacenamiento seguro falló: se pide iniciar sesión de nuevo.
      _cambiar(EstadoSesion.cerrada);
    }
  }

  Future<void> iniciarSesion(String correo, String contrasena) async =>
      _abrir(await _servicio.iniciarSesion(correo, contrasena));

  Future<void> registrar(
    String nombre,
    String correo,
    String contrasena,
  ) async => _abrir(await _servicio.registrar(nombre, correo, contrasena));

  Future<void> cerrarSesion() async {
    _api.token = null;
    _usuario = null;
    _cambiar(EstadoSesion.cerrada);
    await _almacen.borrar();
  }

  Future<void> _abrir(Sesion sesion) async {
    await _almacen.guardar(sesion.token);
    _api.token = sesion.token;
    _usuario = sesion.usuario;
    _cambiar(EstadoSesion.iniciada);
  }

  void _cambiar(EstadoSesion nuevo) {
    _estado = nuevo;
    notifyListeners();
  }
}
