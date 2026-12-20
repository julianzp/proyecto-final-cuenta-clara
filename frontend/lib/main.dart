import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/pagos_provider.dart';
import 'providers/presupuestos_provider.dart';
import 'services/api_cliente.dart';
import 'services/auth_servicio.dart';
import 'services/pagos_servicio.dart';
import 'services/presupuestos_servicio.dart';
import 'services/sesion_almacen.dart';

void main() {
  // Un solo ApiCliente para todos los servicios: comparten el mismo token.
  final api = ApiCliente();

  runApp(
    // Los providers van por encima de MaterialApp para que cualquier
    // pantalla, incluso las abiertas con Navigator, pueda leerlos.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(api, AuthServicio(api), SesionAlmacen()),
        ),
        ChangeNotifierProvider(
          create: (_) => PagosProvider(PagosServicio(api)),
        ),
        ChangeNotifierProvider(
          create: (_) => PresupuestosProvider(PresupuestosServicio(api)),
        ),
      ],
      child: const CuentaClaraApp(),
    ),
  );
}
