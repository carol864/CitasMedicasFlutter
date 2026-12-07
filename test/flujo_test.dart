// Pruebas del recorrido completo: login -> menú -> Mis citas -> menú.
// Comprueban que los cambios se conservan al cambiar de pantalla.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citas_medicas/data/datos_paciente.dart';
import 'package:citas_medicas/main.dart';

Future<void> ingresar(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Usuario'),
    'paciente',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Contraseña'),
    'Demo1234',
  );
  await tester.tap(find.text('Ingresar'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto).first);
  await tester.pumpAndSettle();
}

void main() {
  final copiaOriginal = citas.map((c) => Map<String, dynamic>.from(c)).toList();

  setUp(() {
    usuarioActual = null;
    citas
      ..clear()
      ..addAll(copiaOriginal.map((c) => Map<String, dynamic>.from(c)));
  });

  testWidgets('Cancelar en Mis citas actualiza el menú y se conserva', (
    tester,
  ) async {
    await ingresar(tester);
    expect(find.text('Tu próxima cita'), findsOneWidget);

    // Cancelar la única cita futura.
    await tocar(tester, 'Mis citas');
    await tocar(tester, 'Cancelar cita');
    await tester.tap(find.widgetWithText(FilledButton, 'Sí, cancelar'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // Volver al menú: ya no hay próxima cita.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('No tienes citas próximas'), findsOneWidget);

    // Volver a Mis citas: el cambio se conserva.
    await tocar(tester, 'Mis citas');
    expect(find.text('Activas (1)'), findsOneWidget);
    expect(find.text('Canceladas (2)'), findsOneWidget);
  });

  testWidgets('Atrás en el menú pide confirmar el cierre de sesión', (
    tester,
  ) async {
    await ingresar(tester);

    // Botón "atrás" del sistema (Android).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('¿Cerrar sesión?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsOneWidget);
    expect(usuarioActual, isNotNull);
  });

  testWidgets('Después de cerrar sesión, atrás no regresa al menú', (
    tester,
  ) async {
    await ingresar(tester);
    await tester.tap(find.byTooltip('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);

    // No hay pantallas anteriores a las cuales volver.
    final navegador = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navegador.canPop(), isFalse);
  });
}
