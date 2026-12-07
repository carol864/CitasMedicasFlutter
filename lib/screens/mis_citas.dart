import 'package:flutter/material.dart';

import '../data/datos_paciente.dart';

class MisCitas extends StatefulWidget {
  const MisCitas({super.key});

  @override
  State<MisCitas> createState() => _MisCitasState();
}

class _MisCitasState extends State<MisCitas> {
  // Filtros disponibles: 'Todas' más los cuatro estados.
  final List<String> _filtros = [
    'Todas',
    estadoActiva,
    estadoCancelada,
    estadoAtendida,
    estadoNoAtendida,
  ];
  String _filtro = 'Todas';

  // Evita tocar dos veces un botón mientras se procesa una acción
  // (así una confirmación no se aplica dos veces).
  bool _procesando = false;

  ////////////////////
  // APARIENCIA DE CADA ESTADO: color + ícono + texto
  // (el estado nunca se comunica solo con el color).
  Color _colorEstado(String estado) {
    switch (estado) {
      case estadoActiva:
        return Colors.blue[700]!;
      case estadoCancelada:
        return Colors.red[700]!;
      case estadoAtendida:
        return Colors.green[700]!;
      default:
        return Colors.orange[800]!;
    }
  }

  IconData _iconoEstado(String estado) {
    switch (estado) {
      case estadoActiva:
        return Icons.event_available;
      case estadoCancelada:
        return Icons.cancel;
      case estadoAtendida:
        return Icons.check_circle;
      default:
        return Icons.event_busy;
    }
  }

  // Texto en plural para los filtros y la lista vacía.
  String _plural(String filtro) {
    switch (filtro) {
      case estadoActiva:
        return 'activas';
      case estadoCancelada:
        return 'canceladas';
      case estadoAtendida:
        return 'atendidas';
      case estadoNoAtendida:
        return 'no atendidas';
      default:
        return '';
    }
  }

  int _contar(String filtro) {
    if (filtro == 'Todas') return citas.length;
    return citas.where((c) => c['estado'] == filtro).length;
  }

  ////////////////////
  // ACCIONES

  // Diálogo genérico de confirmación. Devuelve true si el usuario acepta.
  Future<bool> _confirmar({
    required String titulo,
    required String mensaje,
    required String textoAceptar,
    required Color colorAceptar,
  }) async {
    final respuesta = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No, volver'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colorAceptar),
            onPressed: () => Navigator.pop(context, true),
            child: Text(textoAceptar),
          ),
        ],
      ),
    );
    return respuesta == true;
  }

  // Cambia el estado de una cita mostrando un breve estado de carga.
  Future<void> _cambiarEstado(
    Map<String, dynamic> cita,
    String nuevoEstado,
    String mensajeExito,
  ) async {
    setState(() => _procesando = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    // Solo se cambia si la cita sigue activa (no se aplica dos veces).
    if (cita['estado'] == estadoActiva) {
      cita['estado'] = nuevoEstado;
    }
    setState(() => _procesando = false);

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(mensajeExito)));
  }

  Future<void> _cancelar(Map<String, dynamic> cita) async {
    final aceptar = await _confirmar(
      titulo: '¿Cancelar esta cita?',
      mensaje:
          '${cita['medico']} - ${cita['especialidad']}\n'
          '${formatearFecha(cita['fecha'])} a las ${cita['hora']}\n\n'
          'El horario quedará disponible para otros pacientes. '
          'Esta acción no se puede deshacer.',
      textoAceptar: 'Sí, cancelar',
      colorAceptar: Colors.red[700]!,
    );
    if (!aceptar) return;
    await _cambiarEstado(
      cita,
      estadoCancelada,
      'Cita cancelada. El horario quedó disponible.',
    );
  }

  // Control de simulación: solo para citas activas cuya hora ya pasó.
  Future<void> _simularAtencion(
    Map<String, dynamic> cita,
    bool atendida,
  ) async {
    final estado = atendida ? estadoAtendida : estadoNoAtendida;
    final aceptar = await _confirmar(
      titulo: '¿Marcar como "$estado"?',
      mensaje:
          'Simulación: la cita del ${formatearFecha(cita['fecha'])} '
          'a las ${cita['hora']} con ${cita['medico']} '
          'quedará como "$estado".',
      textoAceptar: 'Sí, marcar',
      colorAceptar: _colorEstado(estado),
    );
    if (!aceptar) return;
    await _cambiarEstado(cita, estado, 'Cita marcada como "$estado".');
  }

  ////////////////////
  // WIDGETS

  Widget _etiquetaEstado(String estado) {
    final color = _colorEstado(estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_iconoEstado(estado), size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            estado,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _linea(IconData icono, String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icono, size: 18, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }

  Widget _tarjeta(Map<String, dynamic> cita) {
    final activa = cita['estado'] == estadoActiva;
    final yaPaso = fechaHoraCita(cita).isBefore(DateTime.now());

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado: fecha y hora + estado. Wrap evita recortes en
            // pantallas pequeñas.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(
                  '${formatearFecha(cita['fecha'])} - ${cita['hora']}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _etiquetaEstado(cita['estado']),
              ],
            ),
            const SizedBox(height: 8),
            _linea(Icons.person, cita['medico']),
            _linea(Icons.medical_services, cita['especialidad']),
            _linea(
              Icons.location_on,
              '${cita['sede']} - ${cita['consultorio']}',
            ),

            // Cita activa y futura: se puede cancelar.
            if (activa && !yaPaso) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red[700],
                  ),
                  onPressed: _procesando ? null : () => _cancelar(cita),
                  icon: const Icon(Icons.cancel),
                  label: const Text('Cancelar cita'),
                ),
              ),
            ],

            // Cita activa cuya hora ya pasó: control de simulación.
            if (activa && yaPaso) ...[
              const Divider(height: 24),
              const Row(
                children: [
                  Icon(Icons.science, size: 18, color: Colors.black54),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Simulación: la hora de esta cita ya pasó. '
                      '¿Cómo terminó?',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green[700],
                    ),
                    onPressed: _procesando
                        ? null
                        : () => _simularAtencion(cita, true),
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Marcar atendida'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange[800],
                    ),
                    onPressed: _procesando
                        ? null
                        : () => _simularAtencion(cita, false),
                    icon: const Icon(Icons.event_busy),
                    label: const Text('Marcar no atendida'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _listaVacia() {
    final texto = _filtro == 'Todas'
        ? 'No tienes citas registradas.'
        : 'No tienes citas ${_plural(_filtro)}.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_note, size: 64, color: Colors.black38),
            const SizedBox(height: 12),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtro == 'Todas'
        ? List<Map<String, dynamic>>.from(citas)
        : citas.where((c) => c['estado'] == _filtro).toList();

    // Orden: primero las activas (la más cercana arriba) y después las
    // demás, de la más reciente a la más antigua.
    lista.sort((a, b) {
      final aActiva = a['estado'] == estadoActiva;
      final bActiva = b['estado'] == estadoActiva;
      if (aActiva != bActiva) return aActiva ? -1 : 1;
      if (aActiva) return fechaHoraCita(a).compareTo(fechaHoraCita(b));
      return fechaHoraCita(b).compareTo(fechaHoraCita(a));
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis citas'),
        backgroundColor: Colors.blue[400],
        foregroundColor: Colors.white,
        // Barra de carga mientras se procesa una acción.
        bottom: _procesando
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // FILTRO POR ESTADO (desplazable en pantallas pequeñas)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: _filtros.map((f) {
                  final nombre = f == 'Todas' ? 'Todas' : _plural(f);
                  // Primera letra en mayúscula: 'activas' -> 'Activas'.
                  final etiqueta =
                      '${nombre[0].toUpperCase()}${nombre.substring(1)} '
                      '(${_contar(f)})';
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(etiqueta),
                      selected: _filtro == f,
                      onSelected: (_) => setState(() => _filtro = f),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: lista.isEmpty
                  ? _listaVacia()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: lista.length,
                      itemBuilder: (context, index) => _tarjeta(lista[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
