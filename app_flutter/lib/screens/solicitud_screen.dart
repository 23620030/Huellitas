
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../models/mascota.dart';
import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';
import '../widgets/huellitas_ui.dart';
import '../widgets/campo_texto.dart';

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
  bool enviada = false;

  @override
  void dispose() {
    nombre.dispose();
    telefono.dispose();
    direccion.dispose();
    motivo.dispose();
    super.dispose();
  }

  Future<void> enviar() async {
    if (loading || enviada) return;

    if (nombre.text.trim().isEmpty ||
        telefono.text.trim().isEmpty ||
        direccion.text.trim().isEmpty ||
        motivo.text.trim().isEmpty ||
        !responsable) {
      setState(() {
        message =
            'Completa todos los campos y acepta el compromiso.';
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

      if (!mounted) return;

      setState(() {
        enviada = true;
        message =
            '¡Solicitud enviada! Te avisaremos cuando haya una respuesta.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        message = e.toString().replaceFirst('Exception: ', '');
      });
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

          CampoTexto(
            etiqueta: 'Nombre completo',
            textoAyuda: 'Tu nombre',
            controller: nombre,
            icono: Icons.person_outline,
          ),

          const SizedBox(height: 14),

          CampoTexto(
            etiqueta: 'Teléfono',
            textoAyuda: '55 1234 5678',
            controller: telefono,
            icono: Icons.phone_outlined,
            teclado: TextInputType.phone,
          ),

          const SizedBox(height: 14),

          CampoTexto(
            etiqueta: 'Dirección',
            textoAyuda: 'Calle, número y colonia',
            controller: direccion,
            icono: Icons.location_on_outlined,
          ),

          const SizedBox(height: 14),

          CampoTexto(
            etiqueta: '¿Por qué quieres adoptar?',
            textoAyuda: 'Cuéntanos cómo será su nuevo hogar...',
            controller: motivo,
            icono: Icons.favorite_border,
            maxLineas: 4,
          ),

          const SizedBox(height: 8),

          CheckboxListTile(
            value: responsable,
            onChanged: loading || enviada
                ? null
                : (value) {
                    setState(() {
                      responsable = value ?? false;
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
                  color: enviada
                      ? HuellitasTheme.greenText
                      : Colors.red,
                ),
              ),
            ),

          HButton(
            text: enviada ? 'Solicitud enviada' : 'Enviar solicitud',
            loading: loading,
            onPressed: enviada ? null : enviar,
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
}
