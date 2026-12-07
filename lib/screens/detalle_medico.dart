import 'package:flutter/material.dart';

import 'solicitud_cita.dart';

class DetalleMedico extends StatelessWidget {
  final Map<String, dynamic> medico;

  const DetalleMedico({super.key, required this.medico});

  Widget _dato(String titulo, String valor, IconData icono) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icono),
        title: Text(titulo, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(valor, style: TextStyle(fontStyle: FontStyle.italic)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final horarios = List<String>.from(medico['horarios']);

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalle del profesional'),
        backgroundColor: Colors.blue[400],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 16),
            CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
            SizedBox(height: 12),
            Text(
              medico['nombre'],
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              medico['especialidad'],
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            SizedBox(height: 16),
            _dato('Sede', medico['sede'], Icons.location_city),
            _dato('Consultorio', medico['consultorio'], Icons.meeting_room),
            _dato('Días de atención', medico['dias'], Icons.calendar_month),
            SizedBox(height: 16),
            Text(
              'Horarios disponibles',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: horarios.map((h) => Chip(label: Text(h))).toList(),
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SolicitudCita(medico: medico),
                  ),
                );
              },
              child: Text('Solicitar cita'),
            ),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
