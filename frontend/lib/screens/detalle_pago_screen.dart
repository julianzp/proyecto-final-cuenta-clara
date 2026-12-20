import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pago.dart';
import '../providers/pagos_provider.dart';
import '../utils/formato.dart';
import '../utils/operaciones.dart';
import '../widgets/boton_carga.dart';
import '../widgets/estilo_pago.dart';
import 'formulario_pago_screen.dart';

Future<void> abrirDetalle(BuildContext context, Pago pago) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => DetallePagoScreen(pagoId: pago.id!)),
);

// Recibe solo el id y lee el pago del provider: si se edita, esta pantalla
// muestra el valor nuevo sin tener que devolver datos entre pantallas.
class DetallePagoScreen extends StatefulWidget {
  final String pagoId;
  const DetallePagoScreen({super.key, required this.pagoId});

  @override
  State<DetallePagoScreen> createState() => _DetallePagoScreenState();
}

class _DetallePagoScreenState extends State<DetallePagoScreen> {
  bool _ocupado = false;

  Future<void> _cambiarEstado(Pago pago) async {
    setState(() => _ocupado = true);
    await ejecutarConAviso(
      context,
      () => context.read<PagosProvider>().cambiarEstado(pago),
      exito: pago.pagado ? 'Marcado como pendiente' : 'Marcado como pagado',
    );
    if (mounted) setState(() => _ocupado = false);
  }

  Future<void> _eliminar(Pago pago) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar pago'),
        content: Text('¿Deseas eliminar "${pago.concepto}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmar != true) return;

    setState(() => _ocupado = true);
    final eliminado = await ejecutarConAviso(
      context,
      () => context.read<PagosProvider>().eliminar(pago),
      exito: 'Pago eliminado',
    );
    if (!mounted) return;
    if (eliminado) {
      Navigator.pop(context);
    } else {
      setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pago = context.watch<PagosProvider>().buscarPorId(widget.pagoId);
    // Justo después de eliminar, el pago ya no existe y la pantalla se cierra.
    if (pago == null) return const Scaffold();

    final textos = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del pago'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: _ocupado
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormularioPagoScreen(pagoExistente: pago),
                    ),
                  ),
          ),
          IconButton(
            tooltip: 'Eliminar',
            icon: const Icon(Icons.delete_outline),
            onPressed: _ocupado ? null : () => _eliminar(pago),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Align(child: EtiquetaEstado(pago.estado)),
          const SizedBox(height: 12),
          Text(
            pago.concepto,
            textAlign: TextAlign.center,
            style: textos.titleLarge,
          ),
          Text(
            formatearPesos(pago.monto),
            textAlign: TextAlign.center,
            style: textos.displaySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                _dato(
                  pago.categoria.icono,
                  'Categoría',
                  pago.categoria.etiqueta,
                ),
                _dato(
                  Icons.calendar_month_outlined,
                  'Fecha de vencimiento',
                  formatearFecha(pago.fechaVencimiento),
                ),
                _dato(
                  Icons.note_alt_outlined,
                  'Nota',
                  pago.nota.isEmpty ? 'Sin nota' : pago.nota,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          BotonCarga(
            texto: pago.pagado ? 'Marcar como pendiente' : 'Marcar como pagado',
            cargando: _ocupado,
            alPulsar: () => _cambiarEstado(pago),
          ),
        ],
      ),
    );
  }

  Widget _dato(IconData icono, String titulo, String valor) => ListTile(
    leading: Icon(icono),
    title: Text(titulo, style: Theme.of(context).textTheme.labelMedium),
    subtitle: Text(valor, style: Theme.of(context).textTheme.bodyLarge),
  );
}
