import 'package:flutter/material.dart';

////////////////////
final List<Map<String, dynamic>> especialidades = [
  {'nombre': 'Medicina general', 'icono': Icons.medical_services},
  {'nombre': 'Pediatría', 'icono': Icons.child_care},
  {'nombre': 'Odontología', 'icono': Icons.health_and_safety},
  {'nombre': 'Cardiología', 'icono': Icons.monitor_heart},
  {'nombre': 'Dermatología', 'icono': Icons.spa},
];

////////////////////
final List<String> horariosManana = [
  '07:30',
  '08:00',
  '08:30',
  '09:00',
  '09:30',
  '10:00',
  '10:30',
  '11:00',
];

final List<String> horariosTarde = [
  '13:30',
  '14:00',
  '14:30',
  '15:00',
  '15:30',
  '16:00',
  '16:30',
  '17:00',
];

final List<String> horariosMixtos = [
  '08:00',
  '08:30',
  '09:00',
  '09:30',
  '10:00',
  '14:00',
  '14:30',
  '15:00',
];

////////////////////
final List<Map<String, dynamic>> medicos = [
  {
    'id': 'm1',
    'nombre': 'Dra. Laura Gómez',
    'especialidad': 'Medicina general',
    'sede': 'Sede Norte',
    'consultorio': 'Consultorio 101',
    'dias': 'Lun, Mar, Mié, Jue, Vie',
    'horarios': horariosMixtos,
  },
  {
    'id': 'm2',
    'nombre': 'Dr. Andrés Ramírez',
    'especialidad': 'Medicina general',
    'sede': 'Sede Centro',
    'consultorio': 'Consultorio 204',
    'dias': 'Lun, Mié, Vie',
    'horarios': horariosTarde,
  },
  {
    'id': 'm3',
    'nombre': 'Dra. Camila Torres',
    'especialidad': 'Pediatría',
    'sede': 'Sede Norte',
    'consultorio': 'Consultorio 105',
    'dias': 'Mar, Jue',
    'horarios': horariosManana,
  },
  {
    'id': 'm4',
    'nombre': 'Dr. Felipe Castaño',
    'especialidad': 'Odontología',
    'sede': 'Sede Centro',
    'consultorio': 'Consultorio 302',
    'dias': 'Lun, Mar, Mié, Jue, Vie',
    'horarios': horariosMixtos,
  },
  {
    'id': 'm5',
    'nombre': 'Dra. Valentina Ortiz',
    'especialidad': 'Cardiología',
    'sede': 'Sede Norte',
    'consultorio': 'Consultorio 210',
    'dias': 'Mar, Mié, Vie',
    'horarios': horariosManana,
  },
  {
    'id': 'm6',
    'nombre': 'Dr. Santiago Mejía',
    'especialidad': 'Dermatología',
    'sede': 'Sede Centro',
    'consultorio': 'Consultorio 208',
    'dias': 'Lun, Jue',
    'horarios': horariosTarde,
  },
  {
    'id': 'm7',
    'nombre': 'Dra. Daniela Rojas',
    'especialidad': 'Pediatría',
    'sede': 'Sede Centro',
    'consultorio': 'Consultorio 110',
    'dias': 'Lun, Mié, Vie',
    'horarios': horariosMixtos,
  },
];
