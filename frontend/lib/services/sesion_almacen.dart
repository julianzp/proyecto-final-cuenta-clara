import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Guarda el token en el almacenamiento cifrado del sistema: Keychain en iOS
// y Keystore en Android. La contraseña nunca se guarda en el teléfono.
class SesionAlmacen {
  static const _clave = 'token_sesion';
  final _almacen = const FlutterSecureStorage();

  Future<String?> leer() => _almacen.read(key: _clave);
  Future<void> guardar(String token) =>
      _almacen.write(key: _clave, value: token);
  Future<void> borrar() => _almacen.delete(key: _clave);
}
