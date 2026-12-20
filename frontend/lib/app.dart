import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'config/tema.dart';
import 'providers/auth_provider.dart';
import 'providers/pagos_provider.dart';
import 'providers/presupuestos_provider.dart';
import 'screens/login_screen.dart';
import 'screens/principal_screen.dart';
import 'widgets/estado_vista.dart';

class CuentaClaraApp extends StatefulWidget {
  const CuentaClaraApp({super.key});

  @override
  State<CuentaClaraApp> createState() => _CuentaClaraAppState();
}

class _CuentaClaraAppState extends State<CuentaClaraApp> {
  final _navegador = GlobalKey<NavigatorState>();
  late final AuthProvider _auth;
  EstadoSesion? _estadoAnterior;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthProvider>()..addListener(_alCambiarSesion);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _auth.restaurarSesion(),
    );
  }

  @override
  void dispose() {
    _auth.removeListener(_alCambiarSesion);
    super.dispose();
  }

  // Al entrar o salir se cierran las pantallas abiertas encima (registro,
  // detalle...) y, al salir, se borran los datos del usuario de la memoria.
  void _alCambiarSesion() {
    if (_auth.estado == _estadoAnterior) return;
    _estadoAnterior = _auth.estado;
    _navegador.currentState?.popUntil((ruta) => ruta.isFirst);
    if (_auth.estado == EstadoSesion.cerrada) {
      context.read<PagosProvider>().limpiar();
      context.read<PresupuestosProvider>().limpiar();
    }
  }

  @override
  Widget build(BuildContext context) {
    // select: solo se redibuja si cambia el estado de la sesión.
    final estado = context.select((AuthProvider auth) => auth.estado);
    return MaterialApp(
      title: 'CuentaClara',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navegador,
      theme: crearTema(),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: switch (estado) {
        EstadoSesion.verificando => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        EstadoSesion.sinConexion => Scaffold(
          body: EstadoVista.error(
            detalle: 'No se pudo conectar con el servidor.',
            alReintentar: _auth.restaurarSesion,
          ),
        ),
        EstadoSesion.cerrada => const LoginScreen(),
        EstadoSesion.iniciada => const PrincipalScreen(),
      },
    );
  }
}
