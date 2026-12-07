import 'datos_paciente.dart';

// Junta una fecha con una hora como '08:30'
DateTime unirFechaHora(DateTime fecha, String hora) {
  final partes = hora.split(':');
  return DateTime(
    fecha.year,
    fecha.month,
    fecha.day,
    int.parse(partes[0]),
    int.parse(partes[1]),
  );
}

// Convierte 'Lun, Mié, Vie' en [1, 3, 5]
List<int> diasNumeros(String dias) {
  const nombres = {
    'Lun': 1,
    'Mar': 2,
    'Mié': 3,
    'Jue': 4,
    'Vie': 5,
    'Sáb': 6,
    'Dom': 7,
  };
  return dias.split(', ').map((d) => nombres[d]!).toList();
}

// Devuelve el mensaje de error, o null si la cita se puede agendar
String? validarCita({
  required String medicoId,
  required String identificacion,
  required DateTime fecha,
  required String hora,
}) {
  if (!unirFechaHora(fecha, hora).isAfter(DateTime.now())) {
    return 'No puedes agendar una cita en una fecha u hora pasada.';
  }

  if (horarioOcupado(medicoId, fecha, hora)) {
    return 'Ese horario ya fue tomado con este médico. Elige otro.';
  }

  final yaTiene = citas.any(
    (c) =>
        c['estado'] == estadoActiva &&
        c['identificacion'] == identificacion &&
        mismoDia(c['fecha'], fecha),
  );
  if (yaTiene) {
    return 'Ya tienes una cita activa ese día.';
  }

  return null;
}
