import 'package:flutter/material.dart';

import '../data/datos_paciente.dart';
import 'directorio.dart';
import 'historial.dart';
import 'login.dart';
import 'mis_citas.dart';

// Pide confirmación y, si el usuario acepta, cierra la sesión y vuelve
// al login borrando todas las pantallas anteriores (no se puede volver
// con "atrás"). Es pública para usarla desde cualquier pantalla.
Future<void> confirmarCerrarSesion(BuildContext context) async {
  final confirmar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.logout),
      title: const Text('¿Cerrar sesión?'),
      content: const Text(
        'Tendrás que ingresar de nuevo tu usuario y contraseña.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red[700]),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );

  if (confirmar != true || !context.mounted) return;

  usuarioActual = null;
  final mensajes = ScaffoldMessenger.of(context);
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => const Login()),
    (ruta) => false,
  );
  // Quita mensajes anteriores (p. ej. la bienvenida) para que este se vea ya.
  mensajes
    ..clearSnackBars()
    ..showSnackBar(
      const SnackBar(content: Text('Sesión cerrada correctamente')),
    );
}

class Menu extends StatefulWidget {
  const Menu({super.key});

  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  // Próxima cita activa (la más cercana en el futuro), o null.
  Map<String, dynamic>? _proximaCita() {
    final ahora = DateTime.now();
    final futuras = citas
        .where(
          (c) => c['estado'] == estadoActiva && fechaHoraCita(c).isAfter(ahora),
        )
        .toList();
    if (futuras.isEmpty) return null;
    futuras.sort((a, b) => fechaHoraCita(a).compareTo(fechaHoraCita(b)));
    return futuras.first;
  }

  // Abre una pantalla y, al volver, redibuja el menú para que la
  // "próxima cita" refleje los cambios (citas nuevas o canceladas).
  Future<void> _abrir(Widget pantalla) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pantalla),
    );
    if (mounted) setState(() {});
  }

  Widget _opcion({
    required IconData icono,
    required String titulo,
    required String descripcion,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.blue[400],
          foregroundColor: Colors.white,
          child: Icon(icono),
        ),
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(descripcion),
        trailing: const Icon(Icons.arrow_forward_ios_outlined),
        onTap: onTap,
      ),
    );
  }

  Widget _tarjetaProximaCita() {
    final cita = _proximaCita();

    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              cita == null ? Icons.event_busy : Icons.event_available,
              size: 40,
              color: Colors.blue[700],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: cita == null
                  ? const Text(
                      'No tienes citas próximas.\n'
                      'Busca un profesional en el directorio para agendar.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tu próxima cita',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${formatearFecha(cita['fecha'])} - ${cita['hora']}',
                        ),
                        Text('${cita['medico']} (${cita['especialidad']})'),
                        Text('${cita['sede']} - ${cita['consultorio']}'),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombre = usuarioActual?['nombre'] ?? 'Paciente';

    // PopScope: si el usuario pulsa "atrás" en el menú, en lugar de
    // salir de golpe se le pregunta si quiere cerrar sesión.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) confirmarCerrarSesion(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inicio'),
          backgroundColor: Colors.blue[400],
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              tooltip: 'Cerrar sesión',
              icon: const Icon(Icons.logout),
              onPressed: () => confirmarCerrarSesion(context),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Hola, $nombre',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                '¿Qué deseas hacer hoy?',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 16),
              _tarjetaProximaCita(),
              const SizedBox(height: 16),
              _opcion(
                icono: Icons.search,
                titulo: 'Directorio y solicitud de citas',
                descripcion: 'Busca especialidades y profesionales',
                onTap: () => _abrir(const Directorio()),
              ),
              _opcion(
                icono: Icons.calendar_month,
                titulo: 'Mis citas',
                descripcion: 'Consulta y cancela tus citas',
                onTap: () => _abrir(const MisCitas()),
              ),
              _opcion(
                icono: Icons.history,
                titulo: 'Historial de atención',
                descripcion: 'Registros de atenciones anteriores',
                onTap: () => _abrir(const Historial()),
              ),
              _opcion(
                icono: Icons.logout,
                titulo: 'Cerrar sesión',
                descripcion: 'Salir de tu cuenta',
                onTap: () => confirmarCerrarSesion(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
