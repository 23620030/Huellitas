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

    final c = correo.text.trim();
    final p = password.text;

    if (c.isEmpty || p.isEmpty) {
      setState(() => error = 'Completa todos los campos.');
      return;
    }

    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(c)) {
      setState(() => error = 'Ingresa un correo válido.');
      return;
    }

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final data = await ApiService.login(c, p);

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
      backgroundColor: const Color(0xFFF4EEF8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado
              Text(
                'Huellitas',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: colores.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Un hogar, una nueva oportunidad',
                style: TextStyle(color: colores.onSurfaceVariant),
              ),

              const SizedBox(height: 24),

              // Fotografía principal
              ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Stack(
                  alignment: Alignment.bottomLeft,
                  children: [
                    Image.asset(
                      'assets/images/perro_login.png',
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 180,
                        width: double.infinity,
                        color: colores.primaryContainer,
                        child: Icon(
                          Icons.pets,
                          size: 65,
                          color: colores.primary,
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.all(14),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Text(
                        'Una amistad para siempre',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // Bienvenida
              Text(
                'Qué bueno verte',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colores.onSurface,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Inicia sesión y cambia una vida.',
                style: TextStyle(color: colores.onSurfaceVariant),
              ),

              const SizedBox(height: 24),

              // Formulario
              AbsorbPointer(
                absorbing: cargando,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CampoTexto(
                      etiqueta: 'Correo electrónico',
                      placeholder: 'tu.correo@ejemplo.com',
                      controller: correo,
                      teclado: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    CampoTexto(
                      etiqueta: 'Contraseña',
                      placeholder: '••••••••',
                      controller: password,
                      ocultar: true,
                    ),
                  ],
                ),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Recuperación de contraseña próximamente.',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(color: colores.primary),
                  ),
                ),
              ),

              if (error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colores.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          error!,
                          style: TextStyle(
                            color: colores.onErrorContainer,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => error = null),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),

              // Botón de inicio
              SizedBox(
                width: double.infinity,
                child: BotonPersonalizado(
                  texto: 'Iniciar sesión',
                  cargando: cargando,
                  onPressed: entrar,
                ),
              ),

              const SizedBox(height: 18),

              // Registro
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '¿Primera vez aquí?',
                    style: TextStyle(color: colores.onSurfaceVariant),
                  ),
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
                      'Regístrate',
                      style: TextStyle(
                        color: colores.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
