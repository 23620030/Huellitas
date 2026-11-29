import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../models/mascota.dart';
import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';
import '../widgets/huellitas_ui.dart';

class SolicitudScreen extends StatefulWidget {
  final Mascota mascota;

  const SolicitudScreen({
    super.key,
    required this.mascota,
  });

  @override
  State<SolicitudScreen> createState() => _SolicitudScreenState();
}

class _SolicitudScreenState extends State<SolicitudScreen> {
  final nombre = TextEditingController();
  final telefono = TextEditingController();
  final direccion = TextEditingController();
  final motivo = TextEditingController();

  bool responsable = true;
  bool loading = false;
  String? message;

  @override
  void dispose() {
    nombre.dispose();
    telefono.dispose();
    direccion.dispose();
    motivo.dispose();
    super.dispose();
  }

  Future<void> enviar() async {
    if (nombre.text.trim().isEmpty ||
        telefono.text.trim().isEmpty ||
        direccion.text.trim().isEmpty ||
        motivo.text.trim().isEmpty ||
        !responsable) {
      setState(() {
        message = 'Completa todos los campos y acepta el compromiso.';
      });
      return;
    }

    final token = context.read<SessionProvider>().token;

    setState(() {
      loading = true;
      message = null;
    });

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/solicitudes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'mascota_id': widget.mascota.id,
          'motivo': '''
Nombre: ${nombre.text.trim()}
Teléfono: ${telefono.text.trim()}
Dirección: ${direccion.text.trim()}
Motivo: ${motivo.text.trim()}
''',
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode != 201) {
        throw Exception(
          data['mensaje'] ?? 'No fue posible enviar la solicitud',
        );
      }

      if (mounted) {
        setState(() {
          message =
              '¡Solicitud enviada! Te avisaremos cuando haya una respuesta.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          message = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Un hogar para ${widget.mascota.nombre}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Cuéntanos un poquito sobre ti',
            style: TextStyle(
              color: HuellitasTheme.muted,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  height: 70,
                  child: PetPhoto(
                    url: widget.mascota.imagenUrl,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Estás a un paso de conocerla',
                        style: TextStyle(
                          fontSize: 11,
                          color: HuellitasTheme.muted,
                        ),
                      ),
                      Text(
                        '${widget.mascota.nombre} · ${widget.mascota.raza}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          _field('Nombre completo', nombre, 'Tu nombre'),
          _field(
            'Teléfono',
            telefono,
            '55 1234 5678',
            keyboard: TextInputType.phone,
          ),
          _field(
            'Dirección',
            direccion,
            'Calle, número y colonia',
          ),
          _field(
            '¿Por qué quieres adoptar?',
            motivo,
            'Cuéntanos cómo será su nuevo hogar...',
            maxLines: 4,
          ),

          CheckboxListTile(
            value: responsable,
            onChanged: (v) {
              setState(() {
                responsable = v ?? false;
              });
            },
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'Me comprometo a una adopción responsable.',
              style: TextStyle(
                fontSize: 11,
                color: HuellitasTheme.muted,
              ),
            ),
          ),

          if (message != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                message!,
                style: TextStyle(
                  color: message!.startsWith('!')
                      ? HuellitasTheme.greenText
                      : Colors.red,
                ),
              ),
            ),

          HButton(
            text: 'Enviar solicitud',
            loading: loading,
            onPressed: enviar,
          ),

          const SizedBox(height: 12),

          const Center(
            child: Text(
              'Revisaremos tu solicitud con mucho cariño.',
              style: TextStyle(
                color: HuellitasTheme.muted,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: controller,
            keyboardType: keyboard,
            maxLines: maxLines,
            decoration: InputDecoration(hintText: hint),
          ),
        ],
      ),
    );
  }
}