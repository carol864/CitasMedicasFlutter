import 'package:flutter/material.dart';

import '../data/datos_paciente.dart';

// Historial de atención: SOLO LECTURA. Muestra los registros ficticios y
// predefinidos de `historial` (datos_paciente.dart). No se pueden crear,
// editar ni borrar registros, y no contiene información clínica.
class Historial extends StatefulWidget {
  const Historial({super.key});

  @override
  State<Historial> createState() => _HistorialState();
}

class _HistorialState extends State<Historial> {
  final _busquedaCtrl = TextEditingController();
  String _busqueda = '';

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  // Quita tildes y pasa a minúsculas para que "cardio" encuentre
  // "Cardiología" y "gomez" encuentre "Gómez".
  String _normalizar(String texto) {
    const conTilde = 'áéíóúüñ';
    const sinTilde = 'aeiouun';
    var resultado = texto.toLowerCase();
    for (var i = 0; i < conTilde.length; i++) {
      resultado = resultado.replaceAll(conTilde[i], sinTilde[i]);
    }
    return resultado;
  }

  List<Map<String, dynamic>> _registrosFiltrados() {
    final texto = _normalizar(_busqueda.trim());
    final lista = historial.where((r) {
      if (texto.isEmpty) return true;
      return _normalizar(r['profesional']).contains(texto) ||
          _normalizar(r['especialidad']).contains(texto);
    }).toList();

    // Más reciente primero.
    lista.sort(
      (a, b) => (b['fecha'] as DateTime).compareTo(a['fecha'] as DateTime),
    );
    return lista;
  }

  void _limpiarBusqueda() {
    _busquedaCtrl.clear();
    setState(() => _busqueda = '');
  }

  Widget _tarjeta(Map<String, dynamic> registro) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  formatearFecha(registro['fecha']),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person, size: 18, color: Colors.black54),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${registro['profesional']} - ${registro['especialidad']}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Observación administrativa en un recuadro aparte.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Observación administrativa',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(registro['observacion']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mensajeVacio(String texto, IconData icono) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: Colors.black38),
            const SizedBox(height: 12),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            if (_busqueda.isNotEmpty) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _limpiarBusqueda,
                icon: const Icon(Icons.clear),
                label: const Text('Ver todos los registros'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final registros = _registrosFiltrados();

    Widget contenido;
    if (historial.isEmpty) {
      contenido = _mensajeVacio(
        'Aún no tienes registros de atención.',
        Icons.history,
      );
    } else if (registros.isEmpty) {
      contenido = _mensajeVacio(
        'No hay registros que coincidan con "${_busqueda.trim()}".',
        Icons.search_off,
      );
    } else {
      contenido = ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        // Oculta el teclado al desplazar la lista.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: registros.length,
        itemBuilder: (context, index) => _tarjeta(registros[index]),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de atención'),
        backgroundColor: Colors.blue[400],
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // AVISO: datos ficticios de solo lectura.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Registros ficticios de solo consulta '
                      '(${registros.length} de ${historial.length}).',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
            // BÚSQUEDA por profesional o especialidad.
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _busquedaCtrl,
                textInputAction: TextInputAction.search,
                onChanged: (valor) => setState(() => _busqueda = valor),
                decoration: InputDecoration(
                  labelText: 'Buscar por profesional o especialidad',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: _busqueda.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpiar búsqueda',
                          icon: const Icon(Icons.clear),
                          onPressed: _limpiarBusqueda,
                        ),
                ),
              ),
            ),
            Expanded(child: contenido),
          ],
        ),
      ),
    );
  }
}
