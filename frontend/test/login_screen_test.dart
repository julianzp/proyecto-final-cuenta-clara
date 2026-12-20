import 'package:cuenta_clara/screens/login_screen.dart';
import 'package:cuenta_clara/screens/registro_screen.dart';
import 'package:cuenta_clara/utils/validadores.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('el login valida los campos antes de llamar a la API', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump();
    expect(find.text('El correo es obligatorio'), findsOneWidget);
    expect(find.text('La contraseña es obligatoria'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'sin-arroba');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump();
    expect(find.text('Escribe un correo válido'), findsOneWidget);
  });

  testWidgets('"Siguiente" pasa de la contraseña a su confirmación', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegistroScreen()));
    final campos = find.byType(EditableText);

    await tester.showKeyboard(campos.at(2));
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final confirmacion = tester.widget<EditableText>(campos.at(3));
    expect(confirmacion.focusNode.hasFocus, true);
    expect(tester.widget<EditableText>(campos.at(2)).obscureText, true);
  });

  test('reglas de contraseña y monto', () {
    expect(validarContrasenaNueva('corta1'), isNotNull);
    expect(validarContrasenaNueva('solamenteletras'), isNotNull);
    expect(validarContrasenaNueva('Segura123'), isNull);
    expect(validarMonto('0'), isNotNull);
    expect(validarMonto('120000'), isNull);
  });
}
