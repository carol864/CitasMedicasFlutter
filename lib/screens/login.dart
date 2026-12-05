import 'package:flutter/material.dart';

import '../data/datos_paciente.dart';
import 'directorio.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioCtrl = TextEditingController();
  final _contrasenaCtrl = TextEditingController();

  bool _ocultarContrasena = true;
  bool _cargando = false;
  String? _error; // mensaje cuando las credenciales no coinciden

  @override
  void dispose() {
    _usuarioCtrl.dispose();
    _contrasenaCtrl.dispose();
    super.dispose();
  }

  Future<void> _ingresar() async {
    // Quita el teclado y el error anterior.
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    // 1. Validar que los campos estén completos.
    if (!_formKey.currentState!.validate()) return;

    // 2. Simular la consulta (estado de carga).
    setState(() => _cargando = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    // 3. Validar credenciales contra el usuario de prueba.
    final usuario = _usuarioCtrl.text.trim();
    final contrasena = _contrasenaCtrl.text;
    final correctas = usuario == usuarioPrueba['usuario'] &&
        contrasena == usuarioPrueba['contrasena'];

    if (!correctas) {
      // Se conserva el usuario escrito; solo se limpia la contraseña.
      setState(() {
        _cargando = false;
        _error = 'Usuario o contraseña incorrectos. Intenta de nuevo.';
        _contrasenaCtrl.clear();
      });
      return;
    }

    usuarioActual = usuarioPrueba;
    setState(() => _cargando = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Bienvenida, ${usuarioPrueba['nombre']}')),
    );

    // pushReplacement: al ingresar no se puede volver al login con "atrás".
    // TODO (paso 3): cambiar Directorio por el menú principal.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Directorio()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: SafeArea(
        // SingleChildScrollView: con el teclado abierto se puede desplazar
        // y los campos y el botón siguen accesibles.
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  // IDENTIDAD DE LA APLICACIÓN
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.blue[400],
                    child: const Icon(
                      Icons.local_hospital,
                      size: 56,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Citas Médicas',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Centro de salud',
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 32),

                  // FORMULARIO
                  Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Iniciar sesión',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _usuarioCtrl,
                              enabled: !_cargando,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Usuario',
                                hintText: 'Ej: paciente',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                              validator: (valor) {
                                if (valor == null || valor.trim().isEmpty) {
                                  return 'Ingresa tu usuario';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _contrasenaCtrl,
                              enabled: !_cargando,
                              obscureText: _ocultarContrasena,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _ingresar(),
                              decoration: InputDecoration(
                                labelText: 'Contraseña',
                                prefixIcon: const Icon(Icons.lock),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  tooltip: _ocultarContrasena
                                      ? 'Mostrar contraseña'
                                      : 'Ocultar contraseña',
                                  icon: Icon(
                                    _ocultarContrasena
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(
                                    () => _ocultarContrasena =
                                        !_ocultarContrasena,
                                  ),
                                ),
                              ),
                              validator: (valor) {
                                if (valor == null || valor.isEmpty) {
                                  return 'Ingresa tu contraseña';
                                }
                                if (valor.length < 6) {
                                  return 'La contraseña tiene al menos 6 caracteres';
                                }
                                return null;
                              },
                            ),

                            // MENSAJE DE ERROR (ícono + texto, no solo color)
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Icon(Icons.error, color: Colors.red[700]),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: TextStyle(color: Colors.red[700]),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue[400],
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: _cargando ? null : _ingresar,
                                child: _cargando
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 3,
                                        ),
                                      )
                                    : const Text(
                                        'Ingresar',
                                        style: TextStyle(fontSize: 16),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // CREDENCIALES DE DEMOSTRACIÓN
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline, size: 18),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Demo: usuario "paciente" / contraseña "Demo1234"',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}