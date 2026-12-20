import 'package:flutter/material.dart';

// Mensaje centrado con icono. Sirve para datos vacíos y para errores con
// botón de reintentar; así todas las pantallas se comportan igual.
class EstadoVista extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String detalle;
  final String? textoBoton;
  final VoidCallback? alPulsar;

  const EstadoVista({
    super.key,
    required this.icono,
    required this.titulo,
    required this.detalle,
    this.textoBoton,
    this.alPulsar,
  });

  const EstadoVista.error({
    super.key,
    required this.detalle,
    required VoidCallback alReintentar,
  }) : icono = Icons.cloud_off_outlined,
       titulo = 'No pudimos cargar los datos',
       textoBoton = 'Reintentar',
       alPulsar = alReintentar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 56, color: tema.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              detalle,
              textAlign: TextAlign.center,
              style: TextStyle(color: tema.colorScheme.onSurfaceVariant),
            ),
            if (textoBoton != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: alPulsar, child: Text(textoBoton!)),
            ],
          ],
        ),
      ),
    );
  }
}
