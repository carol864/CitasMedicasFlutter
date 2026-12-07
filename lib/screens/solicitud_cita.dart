import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/datos_paciente.dart';
import '../data/reglas.dart';

class SolicitudCita extends StatefulWidget {
  final Map<String, dynamic> medico;

  const SolicitudCita({super.key, required this.medico});

  @override
  State<SolicitudCita> createState() => _SolicitudCitaState();
}

class _SolicitudCitaState extends State<SolicitudCita> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _documento = TextEditingController();
  final _telefono = TextEditingController();
  DateTime? _fecha;
  String? _hora;

  @override
  void dispose() {
    _nombre.dispose();
    _documento.dispose();
    _telefono.dispose();
    super.dispose();
  }

  void _mensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _elegirFecha() async {
    final dias = diasNumeros(widget.medico['dias']);
    final hoy = DateTime.now();
    final primerDia = DateTime(hoy.year, hoy.month, hoy.day);

    // primer día desde hoy en que el médico atiende
    var inicial = primerDia;
    while (!dias.contains(inicial.weekday)) {
      inicial = inicial.add(Duration(days: 1));
    }

    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha ?? inicial,
      firstDate: primerDia,
      lastDate: inicial.add(Duration(days: 60)),
      selectableDayPredicate: (d) => dias.contains(d.weekday),
    );

    if (elegida != null) {
      setState(() {
        _fecha = elegida;
        _hora = null;
      });
    }
  }

  // Horarios del médico que no han pasado y no están ocupados
  List<String> _horasDisponibles() {
    if (_fecha == null) return [];
    final horarios = List<String>.from(widget.medico['horarios']);
    return horarios
        .where(
          (h) =>
              unirFechaHora(_fecha!, h).isAfter(DateTime.now()) &&
              !horarioOcupado(widget.medico['id'], _fecha!, h),
        )
        .toList();
  }

  void _continuar() {
    if (!_formKey.currentState!.validate()) return;

    if (_fecha == null || _hora == null) {
      _mensaje('Elige la fecha y el horario de la cita.');
      return;
    }

    final error = validarCita(
      medicoId: widget.medico['id'],
      identificacion: _documento.text,
      fecha: _fecha!,
      hora: _hora!,
    );
    if (error != null) {
      _mensaje(error);
      return;
    }

    final Map<String, dynamic> cita = {
      'medicoId': widget.medico['id'],
      'medico': widget.medico['nombre'],
      'especialidad': widget.medico['especialidad'],
      'sede': widget.medico['sede'],
      'consultorio': widget.medico['consultorio'],
      'paciente': _nombre.text.trim(),
      'identificacion': _documento.text,
      'telefono': _telefono.text,
      'fecha': _fecha,
      'hora': _hora,
      'estado': estadoActiva,
    };

    // TEMPORAL: en el paso 4 esto pasa a la pantalla de confirmación
    _mensaje('Cita válida para ${cita['medico']}: pasaría a la confirmación');
  }

  @override
  Widget build(BuildContext context) {
    final disponibles = _horasDisponibles();

    return Scaffold(
      appBar: AppBar(
        title: Text('Solicitar cita'),
        backgroundColor: Colors.blue[400],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: Colors.white,
                child: ListTile(
                  leading: Icon(Icons.person),
                  title: Text(
                    widget.medico['nombre'],
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${widget.medico['especialidad']}\n${widget.medico['sede']} - ${widget.medico['consultorio']}',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  isThreeLine: true,
                ),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _nombre,
                decoration: InputDecoration(
                  labelText: 'Nombre completo',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 3) {
                    return 'Escribe tu nombre completo';
                  }
                  return null;
                },
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _documento,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Número de identificación',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.length < 6 || v.length > 10) {
                    return 'La identificación debe tener entre 6 y 10 dígitos';
                  }
                  return null;
                },
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _telefono,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Teléfono celular',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.length != 10) {
                    return 'El celular debe tener 10 dígitos';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              Text(
                'Fecha de la cita',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Atiende: ${widget.medico['dias']}',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: Size(220, 48)),
                onPressed: _elegirFecha,
                icon: Icon(Icons.calendar_month),
                label: Text(
                  _fecha == null ? 'Elegir fecha' : formatearFecha(_fecha!),
                ),
              ),
              if (_fecha != null) ...[
                SizedBox(height: 16),
                Text(
                  'Horario',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                if (disponibles.isEmpty)
                  Text('No hay horarios disponibles ese día. Elige otra fecha.')
                else
                  Wrap(
                    spacing: 8,
                    children: disponibles
                        .map(
                          (h) => ChoiceChip(
                            label: Text(h),
                            selected: _hora == h,
                            onSelected: (_) {
                              setState(() {
                                _hora = h;
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
              ],
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF42A5F5),
                    foregroundColor: Colors.white,
                    minimumSize: Size(220, 48),
                  ),
                  onPressed: _continuar,
                  child: Text('Continuar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
