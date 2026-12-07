import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:citas_medicas/data/datos_paciente.dart';
import 'package:citas_medicas/screens/historial.dart';

Future<void> abrirHistorial(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: Historial()));
}

Future<void> buscar(WidgetTester tester, String texto) async {
  await tester.enterText(find.byType(TextField), texto);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Muestra todos los registros, el más reciente primero', (
    tester,
  ) async {
    await abrirHistorial(tester);

    expect(
      find.text('Registros ficticios de solo consulta (4 de 4).'),
      findsOneWidget,
    );
    expect(find.text('Observación administrativa'), findsWidgets);

    // El registro más reciente (08/09/2026) aparece arriba de uno más
    // antiguo (21/06/2026).
    final reciente = tester.getTopLeft(find.text('08/09/2026')).dy;
    final antiguo = tester.getTopLeft(find.text('21/06/2026')).dy;
    expect(reciente, lessThan(antiguo));
  });

  testWidgets('Buscar por especialidad sin tildes', (tester) async {
    await abrirHistorial(tester);
    await buscar(tester, 'odontologia');

    expect(find.text('Dr. Felipe Castaño - Odontología'), findsOneWidget);
    expect(
      find.text('Registros ficticios de solo consulta (1 de 4).'),
      findsOneWidget,
    );
  });

  testWidgets('Buscar por profesional', (tester) async {
    await abrirHistorial(tester);
    await buscar(tester, 'gomez');

    expect(find.text('Dra. Laura Gómez - Medicina general'), findsOneWidget);
    expect(
      find.text('Registros ficticios de solo consulta (1 de 4).'),
      findsOneWidget,
    );
  });

  testWidgets('Búsqueda sin resultados y volver a ver todos', (tester) async {
    await abrirHistorial(tester);
    await buscar(tester, 'neurología');

    expect(
      find.text('No hay registros que coincidan con "neurología".'),
      findsOneWidget,
    );

    await tester.tap(find.text('Ver todos los registros'));
    await tester.pumpAndSettle();
    expect(
      find.text('Registros ficticios de solo consulta (4 de 4).'),
      findsOneWidget,
    );
  });

  testWidgets('Historial vacío muestra mensaje', (tester) async {
    final copia = List<Map<String, dynamic>>.from(historial);
    historial.clear();
    addTearDown(() => historial.addAll(copia));

    await abrirHistorial(tester);
    expect(find.text('Aún no tienes registros de atención.'), findsOneWidget);
  });
}
