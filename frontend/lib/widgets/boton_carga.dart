import 'package:flutter/material.dart';

// Botón principal que se bloquea y muestra un indicador mientras espera al
// servidor. Evita que una doble pulsación envíe la operación dos veces.
class BotonCarga extends StatelessWidget {
  final String texto;
  final bool cargando;
  final VoidCallback alPulsar;

  const BotonCarga({
    super.key,
    required this.texto,
    required this.cargando,
    required this.alPulsar,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: cargando ? null : alPulsar,
      child: cargando
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : Text(texto),
    );
  }
}
