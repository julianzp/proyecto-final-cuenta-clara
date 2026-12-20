import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/presupuesto.dart';
import '../providers/presupuestos_provider.dart';
import '../utils/formato.dart';
import '../utils/operaciones.dart';
import '../utils/validadores.dart';
import '../widgets/estado_vista.dart';
import '../widgets/tarjeta_presupuesto.dart';

// Compara lo que suman los pagos de cada mes con el límite por categoría.
class PresupuestoScreen extends StatefulWidget {
  const PresupuestoScreen({super.key});

  @override
  State<PresupuestoScreen> createState() => _PresupuestoScreenState();
}

class _PresupuestoScreenState extends State<PresupuestoScreen> {
  @override
  void initState() {
    super.initState();
    // Se recarga cada vez que se abre la pestaña, porque los pagos pudieron
    // cambiar. La suma la hace PostgreSQL.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PresupuestosProvider>().cargar();
    });
  }

  Future<void> _editarLimite(Presupuesto presupuesto) async {
    final limite = await showDialog<int>(
      context: context,
      builder: (_) => _DialogoLimite(presupuesto: presupuesto),
    );
    if (!mounted || limite == null) return;
    await ejecutarConAviso(
      context,
      () => context.read<PresupuestosProvider>().guardarLimite(
        presupuesto.categoria,
        limite,
      ),
      exito: 'Límite guardado',
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PresupuestosProvider>();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Mes anterior',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => provider.cambiarMes(-1),
            ),
            Text(
              formatearMes(provider.mes),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            IconButton(
              tooltip: 'Mes siguiente',
              icon: const Icon(Icons.chevron_right),
              onPressed: () => provider.cambiarMes(1),
            ),
          ],
        ),
        Expanded(child: _contenido(provider)),
      ],
    );
  }

  Widget _contenido(PresupuestosProvider provider) {
    if (provider.error != null) {
      return EstadoVista.error(
        detalle: provider.error!,
        alReintentar: provider.cargar,
      );
    }
    if (provider.cargando || provider.presupuestos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Text(
          'Pagos del mes: ${formatearPesos(provider.totalGastado)}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Toca una categoría para definir su límite mensual',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        for (final presupuesto in provider.presupuestos)
          TarjetaPresupuesto(
            presupuesto: presupuesto,
            alEditar: () => _editarLimite(presupuesto),
          ),
      ],
    );
  }
}

class _DialogoLimite extends StatefulWidget {
  final Presupuesto presupuesto;
  const _DialogoLimite({required this.presupuesto});

  @override
  State<_DialogoLimite> createState() => _DialogoLimiteState();
}

class _DialogoLimiteState extends State<_DialogoLimite> {
  final _formKey = GlobalKey<FormState>();
  late final _limite = TextEditingController(
    text: widget.presupuesto.limite?.toString() ?? '',
  );

  @override
  void dispose() {
    _limite.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, int.parse(_limite.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Límite de ${widget.presupuesto.categoria.etiqueta}'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _limite,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: validarMonto,
          onFieldSubmitted: (_) => _guardar(),
          decoration: const InputDecoration(
            labelText: 'Límite mensual en COP',
            prefixIcon: Icon(Icons.attach_money),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
