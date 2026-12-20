import 'package:flutter/material.dart';

import '../models/pago.dart';

// Apariencia de las categorías y estados. Está fuera del modelo para que
// este no dependa de Flutter.
extension IconoCategoria on CategoriaPago {
  IconData get icono => switch (this) {
    CategoriaPago.vivienda => Icons.home_outlined,
    CategoriaPago.servicios => Icons.bolt_outlined,
    CategoriaPago.transporte => Icons.directions_bus_outlined,
    CategoriaPago.educacion => Icons.school_outlined,
    CategoriaPago.otros => Icons.category_outlined,
  };
}

// Etiqueta de color con el estado del pago.
class EtiquetaEstado extends StatelessWidget {
  final EstadoPago estado;
  const EtiquetaEstado(this.estado, {super.key});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final (fondo, texto) = switch (estado) {
      EstadoPago.pagado => (
        esquema.primaryContainer,
        esquema.onPrimaryContainer,
      ),
      EstadoPago.vencido => (esquema.errorContainer, esquema.onErrorContainer),
      EstadoPago.venceHoy => (const Color(0xFFFFE6B8), const Color(0xFF5C3B00)),
      EstadoPago.pendiente => (
        esquema.surfaceContainerHighest,
        esquema.onSurfaceVariant,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        estado.etiqueta,
        style: TextStyle(
          color: texto,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
