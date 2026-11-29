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
    setState(() {
      cargando = true;
      error = null;
    });
    try {
      final data = await ApiService.login(correo.text.trim(), password.text);
      if (!mounted) return;
      await context.read<SessionProvider>().iniciarSesion(data);
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.pets, size: 76, color: Color(0xFF8064A8)),
                    const SizedBox(height: 12),
                    Text('Huellitas',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const Text('Un hogar puede cambiar una vida',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    CampoTexto(
                        etiqueta: 'Correo electrónico',
                        controller: correo,
                        icono: Icons.email_outlined,
                        teclado: TextInputType.emailAddress),
                    const SizedBox(height: 14),
                    CampoTexto(
                        etiqueta: 'Contraseña',
                        controller: password,
                        icono: Icons.lock_outline,
                        ocultar: true),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(error!,
                            style: const TextStyle(color: Colors.red)),
                      ),
                    const SizedBox(height: 20),
                    BotonPersonalizado(
                        texto: 'Iniciar sesión',
                        cargando: cargando,
                        onPressed: entrar),
                    TextButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const RegistroScreen())),
                      child: const Text('¿No tienes cuenta? Regístrate'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
