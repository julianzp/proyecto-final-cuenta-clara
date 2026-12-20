import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/pagos_provider.dart';
import '../widgets/estado_vista.dart';
import '../widgets/resumen_pagos.dart';
import '../widgets/tarjeta_pago.dart';
import 'detalle_pago_screen.dart';

// Resumen general y los pagos más urgentes.
class InicioScreen extends StatelessWidget {
  final VoidCallback alVerTodos;
  const InicioScreen({super.key, required this.alVerTodos});

  @override
  Widget build(BuildContext context) {
    // watch: esta pantalla se redibuja cuando el provider notifica cambios.
    final provider = context.watch<PagosProvider>();
    final nombre = context.watch<AuthProvider>().usuario?.nombre ?? '';
    final textos = Theme.of(context).textTheme;

    if (provider.cargando && provider.pagos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null && provider.pagos.isEmpty) {
      return EstadoVista.error(
        detalle: provider.error!,
        alReintentar: provider.cargar,
      );
    }

    // La lista ya viene ordenada por fecha: los primeros son los urgentes.
    final proximos = provider.pendientes.take(4).toList();
    return RefreshIndicator(
      onRefresh: provider.cargar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text('Hola, $nombre', style: textos.titleLarge),
          const SizedBox(height: 12),
          ResumenPagos(
            totalPendiente: provider.totalPendiente,
            totalPagado: provider.totalPagadoEsteMes,
            cantidadVencidos: provider.cantidadVencidos,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text('Próximos pagos', style: textos.titleMedium),
              ),
              TextButton(onPressed: alVerTodos, child: const Text('Ver todos')),
            ],
          ),
          if (proximos.isEmpty)
            const EstadoVista(
              icono: Icons.task_alt,
              titulo: 'No tienes pagos pendientes',
              detalle: 'Registra una factura con el botón "Nuevo pago".',
            )
          else
            for (final pago in proximos)
              TarjetaPago(
                pago: pago,
                alPulsar: () => abrirDetalle(context, pago),
              ),
        ],
      ),
    );
  }
}
