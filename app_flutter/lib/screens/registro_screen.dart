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
  String? mensaje;

  Future<void> registrar() async {
    setState(() {
      cargando = true;
      mensaje = null;
    });
    try {
      await ApiService.registrar(
          nombre: nombre.text.trim(),
          correo: correo.text.trim(),
          password: password.text);
      if (!mounted) return;
      setState(
          () => mensaje = 'Cuenta creada. Regresa al inicio e inicia sesión.');
    } catch (e) {
      setState(() => mensaje = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Crear cuenta')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CampoTexto(
                etiqueta: 'Nombre completo',
                controller: nombre,
                icono: Icons.person_outline),
            const SizedBox(height: 12),
            CampoTexto(
                etiqueta: 'Correo',
                controller: correo,
                icono: Icons.email_outlined,
                teclado: TextInputType.emailAddress),
            const SizedBox(height: 12),
            CampoTexto(
                etiqueta: 'Contraseña (mínimo 6 caracteres)',
                controller: password,
                icono: Icons.lock_outline,
                ocultar: true),
            const SizedBox(height: 20),
            BotonPersonalizado(
                texto: 'Registrarme', cargando: cargando, onPressed: registrar),
            if (mensaje != null)
              Padding(padding: const EdgeInsets.all(12), child: Text(mensaje!)),
          ],
        ),
      );
}
