import 'package:flutter/foundation.dart';

import '../models/pago.dart';
import '../services/api_cliente.dart';
import '../services/pagos_servicio.dart';
import '../utils/formato.dart';

// Fuente de verdad de los pagos en la app. Reemplaza la lista que antes
// vivía en InicioScreen y se modificaba con setState.
class PagosProvider extends ChangeNotifier {
  final PagosServicio _servicio;
  PagosProvider(this._servicio);

  List<Pago> _pagos = [];
  bool _cargando = false;
  String? _error;

  List<Pago> get pagos => List.unmodifiable(_pagos);
  bool get cargando => _cargando;
  String? get error => _error;

  // Datos derivados: se calculan a partir de la lista, así nunca quedan
  // desactualizados respecto a ella.
  List<Pago> get pendientes => _pagos.where((p) => !p.pagado).toList();
  int get totalPendiente => pendientes.fold(0, (suma, p) => suma + p.monto);
  int get cantidadVencidos =>
      _pagos.where((p) => p.estado == EstadoPago.vencido).length;

  int get totalPagadoEsteMes {
    final hoy = DateTime.now();
    return _pagos
        .where(
          (p) =>
              p.pagado &&
              p.fechaVencimiento.year == hoy.year &&
              p.fechaVencimiento.month == hoy.month,
        )
        .fold(0, (suma, p) => suma + p.monto);
  }

  Pago? buscarPorId(String id) =>
      _pagos.where((pago) => pago.id == id).firstOrNull;

  Future<void> cargar() async {
    _cargando = true;
    _error = null;
    notifyListeners(); // La pantalla muestra el indicador de carga.
    try {
      _pagos = await _servicio.listar();
    } on ApiExcepcion catch (error) {
      _error = error.mensaje;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  // Crear y editar comparten formulario; la diferencia es si ya hay id.
  // Los errores se propagan para que la pantalla los muestre.
  Future<void> guardar(Pago pago) async {
    if (pago.id == null) {
      _pagos = [..._pagos, await _servicio.crear(pago)];
      _ordenarYNotificar();
    } else {
      _reemplazar(await _servicio.actualizar(pago));
    }
  }

  Future<void> cambiarEstado(Pago pago) async =>
      _reemplazar(await _servicio.cambiarEstado(pago, !pago.pagado));

  Future<void> eliminar(Pago pago) async {
    await _servicio.eliminar(pago);
    _pagos = _pagos.where((p) => p.id != pago.id).toList();
    notifyListeners();
  }

  // Al cerrar sesión no deben quedar datos del usuario anterior.
  void limpiar() {
    _pagos = [];
    _error = null;
    notifyListeners();
  }

  // Se usa el pago que devolvió el servidor: es lo que quedó guardado.
  void _reemplazar(Pago nuevo) {
    _pagos = [for (final pago in _pagos) pago.id == nuevo.id ? nuevo : pago];
    _ordenarYNotificar();
  }

  void _ordenarYNotificar() {
    _pagos.sort(
      (a, b) =>
          soloFecha(a.fechaVencimiento)
              .compareTo(soloFecha(b.fechaVencimiento)),
    );
    notifyListeners();
  }
}
