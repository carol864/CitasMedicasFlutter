import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citas_medicas/data/datos_paciente.dart';
import 'package:citas_medicas/screens/mis_citas.dart';

Map<String, dynamic> citaPorId(String id) =>
    citas.firstWhere((c) => c['id'] == id);

Future<void> abrirMisCitas(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: MisCitas()));
}

// Desplaza la lista hasta el botón (si está fuera de la vista) y lo toca.
Future<void> tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

// Confirma el diálogo y espera la carga simulada.
Future<void> aceptarDialogo(WidgetTester tester, String boton) async {
  await tester.tap(find.widgetWithText(FilledButton, boton));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
}

void main() {
  // Copia de las citas originales para dejar los datos igual antes de
  // cada prueba (las pruebas cambian estados en memoria).
  final copiaOriginal = citas.map((c) => Map<String, dynamic>.from(c)).toList();

  setUp(() {
    citas
      ..clear()
      ..addAll(copiaOriginal.map((c) => Map<String, dynamic>.from(c)));
  });

  testWidgets('Muestra los filtros con la cantidad de citas', (tester) async {
    await abrirMisCitas(tester);

    expect(find.text('Todas (5)'), findsOneWidget);
    expect(find.text('Activas (2)'), findsOneWidget);
    expect(find.text('Canceladas (1)'), findsOneWidget);
    expect(find.text('Atendidas (1)'), findsOneWidget);
    expect(find.text('No atendidas (1)'), findsOneWidget);
  });

  testWidgets('Filtrar por estado muestra solo esas citas', (tester) async {
    await abrirMisCitas(tester);

    await tester.tap(find.text('Canceladas (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Felipe Castaño'), findsOneWidget);
    expect(find.text('Dra. Laura Gómez'), findsNothing);
  });

  testWidgets('Filtro sin resultados muestra lista vacía', (tester) async {
    citas.removeWhere((c) => c['estado'] == estadoCancelada);
    await abrirMisCitas(tester);

    await tester.tap(find.text('Canceladas (0)'));
    await tester.pumpAndSettle();

    expect(find.text('No tienes citas canceladas.'), findsOneWidget);
  });

  testWidgets('Cancelar: "No, volver" deja la cita activa', (tester) async {
    await abrirMisCitas(tester);

    await tocar(tester, 'Cancelar cita');
    expect(find.text('¿Cancelar esta cita?'), findsOneWidget);

    await tester.tap(find.text('No, volver'));
    await tester.pumpAndSettle();
    expect(citaPorId('c1')['estado'], estadoActiva);
  });

  testWidgets('Cancelar: confirmar cancela y libera el horario', (
    tester,
  ) async {
    final cita = citaPorId('c1');
    expect(horarioOcupado('m1', cita['fecha'], '09:00'), isTrue);

    await abrirMisCitas(tester);
    await tocar(tester, 'Cancelar cita');
    await aceptarDialogo(tester, 'Sí, cancelar');

    expect(cita['estado'], estadoCancelada);
    expect(horarioOcupado('m1', cita['fecha'], '09:00'), isFalse);
    expect(
      find.text('Cita cancelada. El horario quedó disponible.'),
      findsOneWidget,
    );
    expect(find.text('Cancelar cita'), findsNothing); // ya no se ofrece
  });

  testWidgets('Mientras se procesa, los botones se desactivan', (tester) async {
    await abrirMisCitas(tester);
    await tocar(tester, 'Cancelar cita');
    await tester.tap(find.widgetWithText(FilledButton, 'Sí, cancelar'));
    // Avanza solo 100 ms: la carga simulada (600 ms) sigue en curso.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Durante la carga simulada, el botón ya no responde: un segundo
    // toque no repite la cancelación.
    final boton = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Cancelar cita'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(boton.onPressed, isNull);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(citaPorId('c1')['estado'], estadoCancelada);
  });

  testWidgets('Simulación: marcar atendida una cita pasada', (tester) async {
    await abrirMisCitas(tester);

    await tocar(tester, 'Marcar atendida');
    await aceptarDialogo(tester, 'Sí, marcar');

    expect(citaPorId('c2')['estado'], estadoAtendida);
    expect(find.text('Marcar atendida'), findsNothing);
  });

  testWidgets('Simulación: marcar no atendida una cita pasada', (tester) async {
    await abrirMisCitas(tester);

    await tocar(tester, 'Marcar no atendida');
    await aceptarDialogo(tester, 'Sí, marcar');

    expect(citaPorId('c2')['estado'], estadoNoAtendida);
  });
}
