import 'package:flutter/material.dart';

// Campo con botón para mostrar u ocultar la contraseña. Lo usan el login y
// el registro.
class CampoContrasena extends StatefulWidget {
  final TextEditingController controlador;
  final String etiqueta;
  final FormFieldValidator<String> validador;
  final VoidCallback? alEnviar;

  const CampoContrasena({
    super.key,
    required this.controlador,
    required this.validador,
    this.etiqueta = 'Contraseña',
    this.alEnviar,
  });

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      obscureText: _oculta,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: widget.alEnviar == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: (_) => widget.alEnviar?.call(),
      validator: widget.validador,
      decoration: InputDecoration(
        labelText: widget.etiqueta,
        prefixIcon: const Icon(Icons.lock_outline),
        // Sin ExcludeFocus, "Siguiente" en el teclado saltaría al ojo y no al
        // próximo campo.
        suffixIcon: ExcludeFocus(
          child: IconButton(
            tooltip: _oculta ? 'Mostrar contraseña' : 'Ocultar contraseña',
            icon: Icon(
              _oculta
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () => setState(() => _oculta = !_oculta),
          ),
        ),
      ),
    );
  }
}
