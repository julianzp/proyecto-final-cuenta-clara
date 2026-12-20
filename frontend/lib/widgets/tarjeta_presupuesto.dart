import 'package:flutter/material.dart';

import '../models/presupuesto.dart';
import '../utils/formato.dart';
import 'estilo_pago.dart';

class TarjetaPresupuesto extends StatelessWidget {
  final Presupuesto presupuesto;
  final VoidCallback alEditar;

  const TarjetaPresupuesto({
    super.key,
    required this.presupuesto,
    required this.alEditar,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final limite = presupuesto.limite;
    final color = presupuesto.excedido ? esquema.error : esquema.primary;

    final String detalle;
    if (limite == null) {
      detalle = 'Sin límite definido';
    } else if (presupuesto.excedido) {
      detalle =
          'Te pasaste por ${formatearPesos(presupuesto.gastado - limite)}';
    } else {
      detalle = 'Disponible: ${formatearPesos(limite - presupuesto.gastado)}';
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alEditar,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(presupuesto.categoria.icono, color: esquema.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      presupuesto.categoria.etiqueta,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(
                    limite == null ? Icons.add : Icons.edit_outlined,
                    size: 20,
                    color: esquema.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (limite != null) ...[
                LinearProgressIndicator(
                  value: presupuesto.proporcion.clamp(0, 1).toDouble(),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  color: color,
                  backgroundColor: esquema.surfaceContainerHighest,
                ),
                const SizedBox(height: 10),
              ],
              Text(
                limite == null
                    ? formatearPesos(presupuesto.gastado)
                    : '${formatearPesos(presupuesto.gastado)} de ${formatearPesos(limite)}',
              ),
              Text(
                detalle,
                style: TextStyle(
                  color: presupuesto.excedido
                      ? esquema.error
                      : esquema.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
