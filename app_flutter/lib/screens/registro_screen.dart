import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/campo_texto.dart';
import '../widgets/boton_personalizado.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final nombre = TextEditingController();
  final correo = TextEditingController();
  final password = TextEditingController();

  bool cargando = false;
  bool registroExitoso = false;
  String? mensaje;

  void mostrarMensaje(String texto, {bool exitoso = false}) {
    setState(() {
      mensaje = texto;
      registroExitoso = exitoso;
    });
  }

  Future<void> registrar() async {
    if (cargando) return;

    final n = nombre.text.trim();
    final c = correo.text.trim();
    final p = password.text;

    if (n.isEmpty || c.isEmpty || p.isEmpty) {
      mostrarMensaje('Completa todos los campos.');
      return;
    }

    if (n.length < 3) {
      mostrarMensaje('El nombre debe tener al menos 3 caracteres.');
      return;
    }

    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(c)) {
      mostrarMensaje('Ingresa un correo válido.');
      return;
    }

    if (p.length < 6) {
      mostrarMensaje('La contraseña debe tener al menos 6 caracteres.');
      return;
    }

    setState(() {
      cargando = true;
      mensaje = null;
    });

    try {
      await ApiService.registrar(
        nombre: n,
        correo: c,
        password: p,
      );

      if (!mounted) return;

      mostrarMensaje(
        'Cuenta creada. Regresa al inicio e inicia sesión.',
        exitoso: true,
      );
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => cargando = false);
      }
    }
  }

  @override
  void dispose() {
    nombre.dispose();
    correo.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.person_add_alt_1,
                        size: 58,
                        color: colores.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '¡Únete a Huellitas!',
                        textAlign: TextAlign.center,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: colores.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Crea tu cuenta y encuentra a tu nuevo compañero.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colores.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 28),
                      AbsorbPointer(
                        absorbing: cargando,
                        child: Column(
                          children: [
                            CampoTexto(
                              etiqueta: 'Nombre completo',
                              controller: nombre,
                              icono: Icons.person_outline,
                            ),
                            const SizedBox(height: 14),
                            CampoTexto(
                              etiqueta: 'Correo electrónico',
                              controller: correo,
                              icono: Icons.email_outlined,
                              teclado: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 14),
                            CampoTexto(
                              etiqueta: 'Contraseña (mínimo 6 caracteres)',
                              controller: password,
                              icono: Icons.lock_outline,
                              ocultar: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      BotonPersonalizado(
                        texto: 'Crear mi cuenta',
                        cargando: cargando,
                        onPressed: registrar,
                      ),
                      if (mensaje != null) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: registroExitoso
                                ? colores.primaryContainer
                                : colores.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                registroExitoso
                                    ? Icons.check_circle_outline
                                    : Icons.error_outline,
                                color: registroExitoso
                                    ? colores.onPrimaryContainer
                                    : colores.error,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  mensaje!,
                                  style: TextStyle(
                                    color: registroExitoso
                                        ? colores.onPrimaryContainer
                                        : colores.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
