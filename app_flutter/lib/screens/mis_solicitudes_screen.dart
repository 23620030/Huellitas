
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';
import '../widgets/huellitas_ui.dart';

class MisSolicitudesScreen extends StatefulWidget {
  final bool embedded;

  const MisSolicitudesScreen({
    super.key,
    this.embedded = false,
  });

  @override
  State<MisSolicitudesScreen> createState() =>
      _MisSolicitudesScreenState();
}

class _MisSolicitudesScreenState extends State<MisSolicitudesScreen> {
  late Future<List<dynamic>> future;

  Future<List<dynamic>> cargar() async {
    final token = context.read<SessionProvider>().token;

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/solicitudes'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('No se pudieron cargar las solicitudes');
    }

    return jsonDecode(response.body) as List<dynamic>;
  }

  @override
  void initState() {
    super.initState();
    future = cargar();
  }

  Future<void> actualizar() async {
    final nuevaCarga = cargar();

    setState(() {
      future = nuevaCarga;
    });

    await nuevaCarga;
  }

  Color colorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'aprobada':
        return HuellitasTheme.greenText;
      case 'rechazada':
        return Colors.red;
      default:
        return HuellitasTheme.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${snapshot.error}'),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: actualizar,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final items = snapshot.data ?? [];

        return RefreshIndicator(
          onRefresh: actualizar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Cada solicitud, una nueva posibilidad',
                style: TextStyle(
                  color: HuellitasTheme.muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 18),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 65),
                  child: Column(
                    children: [
                      Icon(
                        Icons.assignment_outlined,
                        size: 56,
                        color: HuellitasTheme.purple,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Aún no has enviado solicitudes.',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Cuando solicites adoptar una mascota, aparecerá aquí.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: HuellitasTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...items.map((item) {
                  final estado =
                      item['estado']?.toString() ?? 'Pendiente';
                  final mascota =
                      item['mascota']?.toString() ?? 'Mascota';
                  final id = item['id']?.toString() ?? '';
                  final fecha = item['fecha']?.toString() ?? '';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 13),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFEDE5F4),
                          child: Icon(
                            Icons.pets,
                            color: HuellitasTheme.purple,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mascota,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Solicitud #$id',
                                style: const TextStyle(
                                  color: HuellitasTheme.muted,
                                  fontSize: 11,
                                ),
                              ),
                              if (fecha.isNotEmpty)
                                Text(
                                  fecha,
                                  style: const TextStyle(
                                    color: HuellitasTheme.muted,
                                    fontSize: 10,
                                  ),
                                ),
                              const SizedBox(height: 7),
                              StatusPill(estado),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.circle,
                          size: 10,
                          color: colorEstado(estado),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );

    if (widget.embedded) return body;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis solicitudes'),
        actions: [
          IconButton(
            onPressed: actualizar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: body,
    );
  }
}
