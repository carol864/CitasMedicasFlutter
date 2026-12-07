// Pruebas de adaptación móvil: cada pantalla se dibuja en un teléfono
// pequeño y en uno grande, con y sin teclado abierto. Si algo se recorta
// o se superpone, Flutter lanza un error de "overflow" y la prueba falla.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citas_medicas/screens/historial.dart';
import 'package:citas_medicas/screens/login.dart';
import 'package:citas_medicas/screens/menu.dart';
import 'package:citas_medicas/screens/mis_citas.dart';

const tamanos = {
  'pequeño 320x568': Size(320, 568),
  'grande 412x915': Size(412, 915),
};

// Alto aproximado que ocupa el teclado del teléfono.
const altoTeclado = 300.0;

Future<void> configurarPantalla(
  WidgetTester tester,
  Size tamano, {
  bool teclado = false,
}) async {
  const densidad = 2.0;
  tester.view.devicePixelRatio = densidad;
  tester.view.physicalSize = tamano * densidad;
  if (teclado) {
    tester.view.viewInsets = const FakeViewPadding(
      bottom: altoTeclado * densidad,
    );
  }
  addTearDown(tester.view.reset);
}

void main() {
  for (final entrada in tamanos.entries) {
    final nombre = entrada.key;
    final tamano = entrada.value;

    group('Pantalla $nombre', () {
      testWidgets('Login sin recortes', (tester) async {
        await configurarPantalla(tester, tamano);
        await tester.pumpWidget(const MaterialApp(home: Login()));
        expect(find.text('Ingresar'), findsOneWidget);
      });

      testWidgets('Login con teclado: el botón sigue accesible', (
        tester,
      ) async {
        await configurarPantalla(tester, tamano, teclado: true);
        await tester.pumpWidget(const MaterialApp(home: Login()));

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Usuario'),
          'paciente',
        );
        // Con el teclado abierto se desplaza hasta el botón y se pulsa.
        await tester.ensureVisible(find.text('Ingresar'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ingresar'));
        await tester.pump();

        expect(find.text('Ingresa tu contraseña'), findsOneWidget);
      });

      testWidgets('Menú sin recortes', (tester) async {
        await configurarPantalla(tester, tamano);
        await tester.pumpWidget(const MaterialApp(home: Menu()));
        // Desplaza la lista hasta la última opción.
        await tester.scrollUntilVisible(find.text('Salir de tu cuenta'), 100);
        expect(find.text('Mis citas'), findsOneWidget);
      });

      testWidgets('Mis citas sin recortes', (tester) async {
        await configurarPantalla(tester, tamano);
        await tester.pumpWidget(const MaterialApp(home: MisCitas()));
        expect(find.text('Mis citas'), findsOneWidget);
      });

      testWidgets('Historial con teclado: buscar sin recortes', (tester) async {
        await configurarPantalla(tester, tamano, teclado: true);
        await tester.pumpWidget(const MaterialApp(home: Historial()));

        await tester.enterText(find.byType(TextField), 'neurologia');
        await tester.pumpAndSettle();
        expect(
          find.text('No hay registros que coincidan con "neurologia".'),
          findsOneWidget,
        );
      });
    });
  }
}
