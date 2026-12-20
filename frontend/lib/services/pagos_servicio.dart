import '../models/pago.dart';
import 'api_cliente.dart';

// Traduce cada operación sobre pagos a su endpoint REST.
class PagosServicio {
  final ApiCliente _api;
  PagosServicio(this._api);

  Future<List<Pago>> listar() async {
    final json = await _api.get('/pagos') as List;
    return json.map((elemento) => Pago.fromJson(elemento)).toList();
  }

  Future<Pago> crear(Pago pago) async =>
      Pago.fromJson(await _api.post('/pagos', pago.toJson()));

  Future<Pago> actualizar(Pago pago) async =>
      Pago.fromJson(await _api.put('/pagos/${pago.id}', pago.toJson()));

  Future<Pago> cambiarEstado(Pago pago, bool pagado) async => Pago.fromJson(
    await _api.patch('/pagos/${pago.id}/estado', {'pagado': pagado}),
  );

  Future<void> eliminar(Pago pago) => _api.delete('/pagos/${pago.id}');
}
