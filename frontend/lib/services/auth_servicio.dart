import '../models/usuario.dart';
import 'api_cliente.dart';

typedef Sesion = ({String token, Usuario usuario});

class AuthServicio {
  final ApiCliente _api;
  AuthServicio(this._api);

  Future<Sesion> iniciarSesion(String correo, String contrasena) async {
    final json = await _api.post('/auth/login', {
      'correo': correo,
      'contrasena': contrasena,
    });
    return _leerSesion(json);
  }

  Future<Sesion> registrar(
    String nombre,
    String correo,
    String contrasena,
  ) async {
    final json = await _api.post('/auth/registro', {
      'nombre': nombre,
      'correo': correo,
      'contrasena': contrasena,
    });
    return _leerSesion(json);
  }

  Future<Usuario> obtenerPerfil() async =>
      Usuario.fromJson(await _api.get('/auth/perfil'));

  Sesion _leerSesion(dynamic json) => (
    token: json['token'] as String,
    usuario: Usuario.fromJson(json['usuario']),
  );
}
