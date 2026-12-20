import 'package:flutter/foundation.dart';

import '../models/pago.dart';
import '../models/presupuesto.dart';
import '../services/api_cliente.dart';
import '../services/presupuestos_servicio.dart';

class PresupuestosProvider extends ChangeNotifier {
  final PresupuestosServicio _servicio;
  PresupuestosProvider(this._servicio);

  DateTime _mes = DateTime(DateTime.now().year, DateTime.now().month);
  List<Presupuesto> _presupuestos = [];
  bool _cargando = false;
  String? _error;

  DateTime get mes => _mes;
  List<Presupuesto> get presupuestos => List.unmodifiable(_presupuestos);
  bool get cargando => _cargando;
  String? get error => _error;
  int get totalGastado => _presupuestos.fold(0, (suma, p) => suma + p.gastado);

  Future<void> cargar() async {
    final mesPedido = _mes;
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      final datos = await _servicio.listar(mesPedido);
      // Si mientras tanto se cambió de mes, esta respuesta ya no sirve.
      if (mesPedido != _mes) return;
      _presupuestos = datos;
    } on ApiExcepcion catch (error) {
      if (mesPedido != _mes) return;
      _error = error.mensaje;
    }
    _cargando = false;
    notifyListeners();
  }

  Future<void> cambiarMes(int diferencia) {
    _mes = DateTime(_mes.year, _mes.month + diferencia);
    return cargar();
  }

  Future<void> guardarLimite(CategoriaPago categoria, int limite) async {
    await _servicio.guardar(categoria, limite);
    await cargar();
  }

  void limpiar() {
    _mes = DateTime(DateTime.now().year, DateTime.now().month);
    _presupuestos = [];
    _error = null;
    notifyListeners();
  }
}
