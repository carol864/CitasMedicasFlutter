import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citas_medicas/data/datos_paciente.dart';
import 'package:citas_medicas/main.dart';

Future<void> escribir(WidgetTester tester, String usuario, String clave) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Usuario'), usuario);
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Contraseña'),
    clave,
  );
  await tester.tap(find.text('Ingresar'));
  await tester.pump(); // valida el formulario
}

void main() {
  setUp(() => usuarioActual = null);

  testWidgets('Login: campos vacíos muestran mensajes', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Ingresar'));
    await tester.pump();

    expect(find.text('Ingresa tu usuario'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña'), findsOneWidget);
    expect(usuarioActual, isNull);
  });

  testWidgets('Login: credenciales inválidas conservan el usuario',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await escribir(tester, 'paciente', 'clave123');
    await tester.pump(const Duration(seconds: 1)); // carga simulada

    expect(
      find.text('Usuario o contraseña incorrectos. Intenta de nuevo.'),
      findsOneWidget,
    );
    expect(find.text('paciente'), findsOneWidget); // usuario conservado
    expect(usuarioActual, isNull);
  });

  testWidgets('Login: credenciales válidas ingresan', (tester) async {
    await tester.pumpWidget(const MyApp());
    await escribir(tester, 'paciente', 'Demo1234');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(usuarioActual, isNotNull);
    expect(find.text('Iniciar sesión'), findsNothing);
  });
}
