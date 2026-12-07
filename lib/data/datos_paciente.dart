// USUARIO DE PRUEBA
// Credenciales para la demostración:
//   Usuario:    paciente
//   Contraseña: Demo1234
final Map<String, String> usuarioPrueba = {
  'usuario': 'paciente',
  'contrasena': 'Demo1234',
  'nombre': 'María Fernanda López',
  'identificacion': '1144000123',
  'telefono': '3001234567',
};

// Usuario con sesión iniciada. Es null cuando nadie ha ingresado.
Map<String, String>? usuarioActual;

// ESTADOS DE UNA CITA
const String estadoActiva = 'Activa';
const String estadoCancelada = 'Cancelada';
const String estadoAtendida = 'Atendida';
const String estadoNoAtendida = 'No atendida';

// Fecha de hoy sin hora, para crear fechas relativas a "hoy".
DateTime _hoy() {
  final ahora = DateTime.now();
  return DateTime(ahora.year, ahora.month, ahora.day);
}

DateTime _diasDesdeHoy(int dias) => _hoy().add(Duration(days: dias));

// CITAS PRECARGADAS
// Esta lista es la "base de datos" en memoria de citas.
// La pantalla de solicitud, agrega aquí las citas nuevas y
// Mis citas las lee y cambia su estado.
//
// Un horario está OCUPADO si existe una cita 'Activa' con el mismo
// medicoId, fecha y hora. Por eso, al cancelar una cita (estado
// 'Cancelada') el horario queda libre automáticamente.
//
// Las fechas son relativas a hoy para que la demostración siempre
// tenga citas futuras y pasadas.
final List<Map<String, dynamic>> citas = [
  {
    'id': 'c1',
    'medicoId': 'm1',
    'medico': 'Dra. Laura Gómez',
    'especialidad': 'Medicina general',
    'sede': 'Sede Norte',
    'consultorio': 'Consultorio 101',
    'fecha': _diasDesdeHoy(3),
    'hora': '09:00',
    'paciente': 'María Fernanda López',
    'identificacion': '1144000123',
    'telefono': '3001234567',
    'estado': estadoActiva,
  },
  {
    // Cita activa cuya hora ya pasó: sirve para demostrar el control
    // de simulación "Marcar atendida / no atendida".
    'id': 'c2',
    'medicoId': 'm5',
    'medico': 'Dra. Valentina Ortiz',
    'especialidad': 'Cardiología',
    'sede': 'Sede Norte',
    'consultorio': 'Consultorio 210',
    'fecha': _diasDesdeHoy(-1),
    'hora': '08:30',
    'paciente': 'María Fernanda López',
    'identificacion': '1144000123',
    'telefono': '3001234567',
    'estado': estadoActiva,
  },
  {
    'id': 'c3',
    'medicoId': 'm4',
    'medico': 'Dr. Felipe Castaño',
    'especialidad': 'Odontología',
    'sede': 'Sede Centro',
    'consultorio': 'Consultorio 302',
    'fecha': _diasDesdeHoy(5),
    'hora': '14:00',
    'paciente': 'María Fernanda López',
    'identificacion': '1144000123',
    'telefono': '3001234567',
    'estado': estadoCancelada,
  },
  {
    'id': 'c4',
    'medicoId': 'm6',
    'medico': 'Dr. Santiago Mejía',
    'especialidad': 'Dermatología',
    'sede': 'Sede Centro',
    'consultorio': 'Consultorio 208',
    'fecha': _diasDesdeHoy(-10),
    'hora': '15:30',
    'paciente': 'María Fernanda López',
    'identificacion': '1144000123',
    'telefono': '3001234567',
    'estado': estadoAtendida,
  },
  {
    'id': 'c5',
    'medicoId': 'm2',
    'medico': 'Dr. Andrés Ramírez',
    'especialidad': 'Medicina general',
    'sede': 'Sede Centro',
    'consultorio': 'Consultorio 204',
    'fecha': _diasDesdeHoy(-20),
    'hora': '14:30',
    'paciente': 'María Fernanda López',
    'identificacion': '1144000123',
    'telefono': '3001234567',
    'estado': estadoNoAtendida,
  },
];

// HISTORIAL DE ATENCIÓN
// Registros ficticios y predefinidos (solo lectura). Contienen únicamente
// observaciones administrativas: no hay diagnósticos ni prescripciones.
final List<Map<String, dynamic>> historial = [
  {
    'fecha': DateTime(2026, 2, 12),
    'profesional': 'Dra. Laura Gómez',
    'especialidad': 'Medicina general',
    'observacion': 'Paciente asistió puntualmente. Control de rutina.',
  },
  {
    'fecha': DateTime(2026, 4, 3),
    'profesional': 'Dr. Felipe Castaño',
    'especialidad': 'Odontología',
    'observacion': 'Asistió. Se recomienda agendar limpieza en 6 meses.',
  },
  {
    'fecha': DateTime(2026, 6, 21),
    'profesional': 'Dra. Daniela Rojas',
    'especialidad': 'Pediatría',
    'observacion': 'Consulta reprogramada por solicitud del paciente.',
  },
  {
    'fecha': DateTime(2026, 9, 8),
    'profesional': 'Dra. Valentina Ortiz',
    'especialidad': 'Cardiología',
    'observacion': 'Asistió. Entregó documentos de afiliación actualizados.',
  },
];

// FUNCIONES DE APOYO

// Formato dd/mm/aaaa, sin paquetes externos.
String formatearFecha(DateTime fecha) {
  final d = fecha.day.toString().padLeft(2, '0');
  final m = fecha.month.toString().padLeft(2, '0');
  return '$d/$m/${fecha.year}';
}

// Une la fecha de la cita con su hora ('HH:mm') en un solo DateTime.
DateTime fechaHoraCita(Map<String, dynamic> cita) {
  final fecha = cita['fecha'] as DateTime;
  final partes = (cita['hora'] as String).split(':');
  return DateTime(
    fecha.year,
    fecha.month,
    fecha.day,
    int.parse(partes[0]),
    int.parse(partes[1]),
  );
}

// true si las dos fechas son el mismo día (sin importar la hora).
bool mismoDia(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// Un horario está ocupado si hay una cita ACTIVA con ese médico, ese día
// y esa hora. Las citas canceladas no cuentan: por eso al cancelar una
// cita su horario queda libre de inmediato para otro paciente.
bool horarioOcupado(String medicoId, DateTime fecha, String hora) {
  return citas.any(
    (c) =>
        c['estado'] == estadoActiva &&
        c['medicoId'] == medicoId &&
        mismoDia(c['fecha'], fecha) &&
        c['hora'] == hora,
  );
}
