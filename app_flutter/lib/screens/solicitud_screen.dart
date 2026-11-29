import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../config/api_config.dart';
import '../models/mascota.dart';
import '../providers/session_provider.dart';

class SolicitudScreen extends StatefulWidget {
  final Mascota mascota;
  const SolicitudScreen({super.key, required this.mascota});
  @override
  State<SolicitudScreen> createState() => _SolicitudScreenState();
}

class _SolicitudScreenState extends State<SolicitudScreen> {
  final motivo = TextEditingController();
  String? mensaje;
  bool cargando = false;

  Future<void> enviar() async {
    final token = context.read<SessionProvider>().token;
    setState(() {
      cargando = true;
      mensaje = null;
    });
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/solicitudes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode(
            {'mascota_id': widget.mascota.id, 'motivo': motivo.text.trim()}),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode != 201)
        throw Exception(data['mensaje'] ?? 'Error al enviar');
      setState(() => mensaje = '¡Solicitud enviada correctamente!');
    } catch (e) {
      setState(() => mensaje = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Solicitud de adopción')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Text('¿Por qué deseas adoptar a ${widget.mascota.nombre}?'),
          const SizedBox(height: 12),
          TextField(
              controller: motivo,
              maxLines: 5,
              decoration: const InputDecoration(
                  hintText:
                      'Cuéntanos sobre tu hogar y cómo cuidarías a la mascota')),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: cargando || motivo.text.trim().isEmpty ? null : enviar,
            child: Text(cargando ? 'Enviando...' : 'Enviar solicitud'),
          ),
          if (mensaje != null)
            Padding(padding: const EdgeInsets.all(12), child: Text(mensaje!)),
        ]),
      );
}
