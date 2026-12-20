import 'dart:convert';

import 'package:cuenta_clara/models/pago.dart';
import 'package:cuenta_clara/providers/pagos_provider.dart';
import 'package:cuenta_clara/services/api_cliente.dart';
import 'package:cuenta_clara/services/pagos_servicio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> pagoJson(String id, {bool pagado = false}) => {
  'id': id,
  'concepto': 'Energía',
  'categoria': 'servicios',
  'monto': 145000,
  'fechaVencimiento': '2026-03-05',
  'pagado': pagado,
  'nota': '',
};

http.Response responder(Object cuerpo, [int codigo = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(cuerpo)), codigo);

PagosProvider crearProvider(MockClientHandler manejador) =>
    PagosProvider(PagosServicio(ApiCliente(cliente: MockClient(manejador))));

void main() {
  test('cargar convierte el JSON y calcula los totales', () async {
    final provider = crearProvider(
      (_) async => responder([pagoJson('1'), pagoJson('2', pagado: true)]),
    );

    await provider.cargar();

    expect(provider.pagos, hasLength(2));
    expect(provider.pagos.first.concepto, 'Energía');
    expect(provider.totalPendiente, 145000);
    expect(provider.cargando, false);
  });

  test('cargar guarda el mensaje si no hay conexión', () async {
    final provider = crearProvider(
      (_) async => throw http.ClientException('sin red'),
    );

    await provider.cargar();

    expect(provider.error, contains('No se pudo conectar'));
    expect(provider.cargando, false);
  });

  test('cambiarEstado reemplaza el pago con lo que devuelve la API', () async {
    final provider = crearProvider((peticion) async {
      if (peticion.method == 'GET') return responder([pagoJson('1')]);
      expect(peticion.method, 'PATCH');
      expect(peticion.url.path, endsWith('/pagos/1/estado'));
      expect(jsonDecode(peticion.body), {'pagado': true});
      return responder(pagoJson('1', pagado: true));
    });

    await provider.cargar();
    await provider.cambiarEstado(provider.pagos.single);

    expect(provider.pagos.single.pagado, true);
  });

  test('si el servidor rechaza un pago, la lista no cambia', () async {
    final provider = crearProvider(
      (_) async => responder({
        'error': {'mensaje': 'Revise los datos ingresados'},
      }, 400),
    );

    await expectLater(
      provider.guardar(Pago.fromJson(pagoJson('1'))),
      throwsA(
        isA<ApiExcepcion>().having(
          (e) => e.mensaje,
          'mensaje',
          'Revise los datos ingresados',
        ),
      ),
    );
    expect(provider.pagos, isEmpty);
  });

  test('un 401 con token avisa que la sesión expiró', () async {
    var expiro = false;
    final api = ApiCliente(
      cliente: MockClient(
        (_) async => responder({
          'error': {'mensaje': 'La sesión expiró'},
        }, 401),
      ),
    )..token = 'viejo';
    api.alExpirarSesion = () => expiro = true;

    await expectLater(api.get('/pagos'), throwsA(isA<ApiExcepcion>()));
    expect(expiro, true);
  });
}
