import '../models/pago.dart';
import '../models/presupuesto.dart';
import '../utils/formato.dart';
import 'api_cliente.dart';

class PresupuestosServicio {
  final ApiCliente _api;
  PresupuestosServicio(this._api);

  Future<List<Presupuesto>> listar(DateTime mes) async {
    final texto = fechaParaApi(mes).substring(0, 7); // AAAA-MM
    final json = await _api.get('/presupuestos?mes=$texto') as List;
    return json.map((elemento) => Presupuesto.fromJson(elemento)).toList();
  }

  Future<void> guardar(CategoriaPago categoria, int limite) =>
      _api.put('/presupuestos/${categoria.name}', {'limite': limite});
}
