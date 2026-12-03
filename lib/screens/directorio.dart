import 'package:flutter/material.dart';

import '../data/datos.dart';
import 'detalle_medico.dart';

class Directorio extends StatefulWidget {
  const Directorio({super.key});

  @override
  State<Directorio> createState() => _DirectorioState();
}

class _DirectorioState extends State<Directorio> {
  String _filtro = 'Todas';

  Widget _tarjeta(Map<String, dynamic> medico) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(Icons.person),
        title: Text(
          medico['nombre'],
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${medico['especialidad']}\n${medico['sede']} - ${medico['consultorio']}',
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
        isThreeLine: true,
        trailing: Icon(Icons.arrow_forward_ios_outlined),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetalleMedico(medico: medico),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final opciones = [
      'Todas',
      ...especialidades.map((e) => e['nombre'] as String),
    ];

    final lista = _filtro == 'Todas'
        ? medicos
        : medicos.where((m) => m['especialidad'] == _filtro).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Directorio médico'),
        backgroundColor: Colors.blue[400],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: DropdownButton<String>(
              value: _filtro,
              isExpanded: true,
              items: opciones
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              onChanged: (valor) {
                setState(() {
                  _filtro = valor!;
                });
              },
            ),
          ),
          Expanded(
            child: lista.isEmpty
                ? Center(
                    child: Text('No hay profesionales para esta especialidad.'),
                  )
                : ListView.builder(
                    itemCount: lista.length,
                    itemBuilder: (BuildContext context, int index) {
                      return _tarjeta(lista[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
