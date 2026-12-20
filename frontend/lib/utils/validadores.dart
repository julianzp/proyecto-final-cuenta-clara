// Reglas de los formularios. Devuelven el mensaje de error, o null si el
// valor es correcto. El servidor repite estas reglas por seguridad.
const montoMaximo = 1000000000;

String? validarNombre(String? valor) =>
    (valor?.trim().length ?? 0) < 2 ? 'Escribe tu nombre' : null;

String? validarCorreo(String? valor) {
  final correo = valor?.trim() ?? '';
  if (correo.isEmpty) return 'El correo es obligatorio';
  final formato = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  return formato.hasMatch(correo) ? null : 'Escribe un correo válido';
}

String? validarContrasenaNueva(String? valor) {
  final clave = valor ?? '';
  final tieneLetra = RegExp('[a-zA-Z]').hasMatch(clave);
  final tieneNumero = RegExp('[0-9]').hasMatch(clave);
  if (clave.length < 8 || !tieneLetra || !tieneNumero) {
    return 'Mínimo 8 caracteres, con letras y números';
  }
  return null;
}

String? validarConcepto(String? valor) =>
    (valor?.trim() ?? '').isEmpty ? 'El concepto es obligatorio' : null;

String? validarMonto(String? valor) {
  final monto = int.tryParse(valor?.trim() ?? '');
  if (monto == null || monto <= 0) return 'El monto debe ser mayor a cero';
  if (monto > montoMaximo) return 'El monto es demasiado alto';
  return null;
}
