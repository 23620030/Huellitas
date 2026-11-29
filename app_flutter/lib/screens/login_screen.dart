import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../services/api_service.dart';
import '../widgets/boton_personalizado.dart';
import '../widgets/campo_texto.dart';
import 'registro_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final correo = TextEditingController();
  final password = TextEditingController();

  bool cargando = false;
  String? error;

  Future<void> entrar() async {
    if (cargando) return;
    final correoIngresado = correo.text.trim();
    final passwordIngresada = password.text;

    // Validar campos vacíos
    if (correoIngresado.isEmpty || passwordIngresada.isEmpty) {
      setState(() {
        error = 'Por favor, completa todos los campos.';
      });
      return;
    }

    // Validar formato del correo
    final expresionCorreo = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

    if (!expresionCorreo.hasMatch(correoIngresado)) {
      setState(() {
        error = 'Ingresa un correo electrónico válido.';
      });
      return;
    }

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final data = await ApiService.login(
        correoIngresado,
        passwordIngresada,
      );

      if (!mounted) return;

      await context.read<SessionProvider>().iniciarSesion(data);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => cargando = false);
      }
    }
  }

  @override
  void dispose() {
    correo.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                color: Colors.white,
                elevation: 2,
                shadowColor: colores.primary.withOpacity(0.12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 105,
                        height: 105,
                        decoration: BoxDecoration(
                          color: colores.primary.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.pets,
                          size: 58,
                          color: colores.primary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Huellitas',
                        textAlign: TextAlign.center,
                        style:
                            Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  color: colores.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Un hogar puede cambiar una vida',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colores.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Bienvenido',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ingresa tus datos para continuar',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      AbsorbPointer(
                        absorbing: cargando,
                        child: CampoTexto(
                          etiqueta: 'Correo electrónico',
                          controller: correo,
                          icono: Icons.email_outlined,
                          teclado: TextInputType.emailAddress,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AbsorbPointer(
                        absorbing: cargando,
                        child: CampoTexto(
                          etiqueta: 'Contraseña',
                          controller: password,
                          icono: Icons.lock_outline,
                          ocultar: true,
                        ),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colores.errorContainer,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colores.error.withOpacity(0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: colores.error,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  error!,
                                  style: TextStyle(
                                    color: colores.onErrorContainer,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Cerrar mensaje',
                                onPressed: () {
                                  setState(() {
                                    error = null;
                                  });
                                },
                                icon: Icon(
                                  Icons.close,
                                  color: colores.error,
                                  size: 19,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      BotonPersonalizado(
                        texto: 'Iniciar sesión',
                        cargando: cargando,
                        onPressed: entrar,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: cargando
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RegistroScreen(),
                                  ),
                                );
                              },
                        child: Text(
                          '¿No tienes cuenta? Regístrate',
                          style: TextStyle(
                            color: colores.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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
