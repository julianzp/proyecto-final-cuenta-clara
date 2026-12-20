import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/operaciones.dart';
import '../utils/validadores.dart';
import '../widgets/boton_carga.dart';
import '../widgets/campo_contrasena.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmacion = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _contrasena.dispose();
    _confirmacion.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (_enviando || !_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    await ejecutarConAviso(
      context,
      () => context.read<AuthProvider>().registrar(
        _nombre.text.trim(),
        _correo.text.trim(),
        _contrasena.text,
      ),
    );
    if (mounted) setState(() => _enviando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _nombre,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: validarNombre,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              validator: validarCorreo,
              decoration: const InputDecoration(
                labelText: 'Correo',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 16),
            CampoContrasena(
              controlador: _contrasena,
              validador: validarContrasenaNueva,
            ),
            const SizedBox(height: 16),
            CampoContrasena(
              controlador: _confirmacion,
              etiqueta: 'Confirmar contraseña',
              alEnviar: _registrar,
              validador: (valor) => valor == _contrasena.text
                  ? null
                  : 'Las contraseñas no coinciden',
            ),
            const SizedBox(height: 24),
            BotonCarga(
              texto: 'Crear cuenta',
              cargando: _enviando,
              alPulsar: _registrar,
            ),
          ],
        ),
      ),
    );
  }
}
