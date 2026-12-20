import 'package:flutter/material.dart';

import '../utils/formato.dart';

// Widget reutilizable: solo recibe datos y dibuja el resumen.
class ResumenPagos extends StatelessWidget {
  final int totalPendiente;
  final int totalPagado;
  final int cantidadVencidos;

  const ResumenPagos({
    super.key,
    required this.totalPendiente,
    required this.totalPagado,
    required this.cantidadVencidos,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: esquema.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: esquema.onPrimary),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Por pagar'),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatearPesos(totalPendiente),
                style: textos.displaySmall?.copyWith(
                  color: esquema.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _dato('Pagado este mes', formatearPesos(totalPagado)),
                _dato('Vencidos', '$cantidadVencidos'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dato(String titulo, String valor) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: const TextStyle(fontSize: 12)),
        Text(
          valor,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
