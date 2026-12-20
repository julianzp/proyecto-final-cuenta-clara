import 'package:flutter/material.dart';

import '../models/pago.dart';
import '../utils/formato.dart';
import 'estilo_pago.dart';

// Widget reutilizable: solo recibe un pago y lo dibuja. La usan Inicio y Pagos.
class TarjetaPago extends StatelessWidget {
  final Pago pago;
  final VoidCallback alPulsar;

  const TarjetaPago({super.key, required this.pago, required this.alPulsar});

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: alPulsar,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(child: Icon(pago.categoria.icono)),
        title: Text(
          pago.concepto,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('Vence ${formatearFecha(pago.fechaVencimiento)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(formatearPesos(pago.monto), style: textos.titleSmall),
            const SizedBox(height: 4),
            EtiquetaEstado(pago.estado),
          ],
        ),
      ),
    );
  }
}
