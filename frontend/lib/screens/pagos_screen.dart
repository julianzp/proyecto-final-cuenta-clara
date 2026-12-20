import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pago.dart';
import '../providers/pagos_provider.dart';
import '../widgets/estado_vista.dart';
import '../widgets/tarjeta_pago.dart';
import 'detalle_pago_screen.dart';

enum _Filtro {
  todos('Todos'),
  pendientes('Pendientes'),
  vencidos('Vencidos'),
  pagados('Pagados');

  final String etiqueta;
  const _Filtro(this.etiqueta);

  bool acepta(Pago pago) => switch (this) {
    todos => true,
    pendientes => !pago.pagado,
    vencidos => pago.estado == EstadoPago.vencido,
    pagados => pago.pagado,
  };
}

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  // Filtro y búsqueda solo importan aquí: son estado local (setState).
  // Los pagos son compartidos: viven en PagosProvider.
  _Filtro _filtro = _Filtro.todos;
  String _busqueda = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PagosProvider>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            onChanged: (texto) =>
                setState(() => _busqueda = texto.trim().toLowerCase()),
            decoration: const InputDecoration(
              hintText: 'Buscar por concepto',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final filtro in _Filtro.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filtro.etiqueta),
                    selected: filtro == _filtro,
                    onSelected: (_) => setState(() => _filtro = filtro),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _contenido(provider)),
      ],
    );
  }

  Widget _contenido(PagosProvider provider) {
    if (provider.cargando && provider.pagos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null && provider.pagos.isEmpty) {
      return EstadoVista.error(
        detalle: provider.error!,
        alReintentar: provider.cargar,
      );
    }

    final visibles = provider.pagos
        .where(
          (pago) =>
              _filtro.acepta(pago) &&
              pago.concepto.toLowerCase().contains(_busqueda),
        )
        .toList();
    if (visibles.isEmpty) {
      return provider.pagos.isEmpty
          ? const EstadoVista(
              icono: Icons.receipt_long_outlined,
              titulo: 'Aún no tienes pagos',
              detalle: 'Registra el primero con el botón "Nuevo pago".',
            )
          : const EstadoVista(
              icono: Icons.search_off,
              titulo: 'Sin resultados',
              detalle: 'Prueba con otro filtro u otra búsqueda.',
            );
    }

    return RefreshIndicator(
      onRefresh: provider.cargar,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        itemCount: visibles.length,
        itemBuilder: (context, indice) => TarjetaPago(
          key: ValueKey(visibles[indice].id),
          pago: visibles[indice],
          alPulsar: () => abrirDetalle(context, visibles[indice]),
        ),
      ),
    );
  }
}
