import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pagos_provider.dart';
import 'formulario_pago_screen.dart';
import 'inicio_screen.dart';
import 'pagos_screen.dart';
import 'perfil_screen.dart';
import 'presupuesto_screen.dart';

// Contenedor con la barra de navegación inferior. Cada pestaña es una
// pantalla independiente; aquí solo se decide cuál se muestra.
class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  int _indice = 0;

  @override
  void initState() {
    super.initState();
    // cargar() notifica de inmediato y eso no se permite durante build, por
    // eso se espera a que termine de dibujarse el primer cuadro.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PagosProvider>().cargar();
    });
  }

  void _irA(int indice) => setState(() => _indice = indice);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          const ['CuentaClara', 'Mis pagos', 'Presupuesto', 'Perfil'][_indice],
        ),
      ),
      body: switch (_indice) {
        0 => InicioScreen(alVerTodos: () => _irA(1)),
        1 => const PagosScreen(),
        2 => const PresupuestoScreen(),
        _ => const PerfilScreen(),
      },
      floatingActionButton: _indice < 2
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FormularioPagoScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo pago'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: _irA,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pagos',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Presupuesto',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
