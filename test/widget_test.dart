import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citas_medicas/data/datos_paciente.dart';
import 'package:citas_medicas/main.dart';

Future<void> escribir(WidgetTester tester, String usuario, String clave) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Usuario'),
    usuario,
  );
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

  testWidgets('Login: contraseña corta muestra mensaje', (tester) async {
    await tester.pumpWidget(const MyApp());
    await escribir(tester, 'paciente', '123');

    expect(
      find.text('La contraseña tiene al menos 6 caracteres'),
      findsOneWidget,
    );
    expect(usuarioActual, isNull);
  });

  testWidgets('Login: credenciales inválidas conservan el usuario', (
    tester,
  ) async {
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

  // Inicia sesión con el usuario de prueba y deja la app en el menú.
  Future<void> ingresar(WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await escribir(tester, 'paciente', 'Demo1234');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('Menú: muestra saludo, próxima cita y opciones', (tester) async {
    await ingresar(tester);

    expect(find.text('Hola, María Fernanda López'), findsOneWidget);
    expect(find.text('Tu próxima cita'), findsOneWidget);
    expect(find.text('Mis citas'), findsOneWidget);
    expect(find.text('Historial de atención'), findsOneWidget);
  });

  testWidgets('Menú: abrir una opción y regresar al menú', (tester) async {
    await ingresar(tester);

    await tester.tap(find.text('Mis citas'));
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('Cerrar sesión: cancelar mantiene la sesión', (tester) async {
    await ingresar(tester);

    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cerrar sesión?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsOneWidget);
    expect(usuarioActual, isNotNull);
  });

  testWidgets('Cerrar sesión: confirmar vuelve al login', (tester) async {
    await ingresar(tester);

    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Sesión cerrada correctamente'), findsOneWidget);
    expect(usuarioActual, isNull);
  });
}
