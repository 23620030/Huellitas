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

class _MisSolicitudesScreenState
    extends State<MisSolicitudesScreen> {
  late Future<List<dynamic>> future;

  Future<List<dynamic>> cargar() async {
    final token = context.read<SessionProvider>().token;

    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/solicitudes'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (r.statusCode != 200) {
      throw Exception('No se pudieron cargar las solicitudes');
    }

    return jsonDecode(r.body) as List<dynamic>;
  }

  @override
  void initState() {
    super.initState();

    future = Future.value([]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          future = cargar();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (s.hasError) {
          return Center(child: Text('${s.error}'));
        }

        final items = s.data ?? [];

        if (items.isEmpty) {
          return const Center(
            child: Text('Aún no has enviado solicitudes.'),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {
              future = cargar();
            });
          },
          child: ListView(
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

              ...items.map((item) {
                final estado =
                    (item['estado'] ?? 'Pendiente').toString();

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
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
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['mascota'] ?? 'Mascota',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Solicitud #${item['id'] ?? ''}',
                              style: const TextStyle(
                                color: HuellitasTheme.muted,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              item['fecha']?.toString() ?? '',
                              style: const TextStyle(
                                color: HuellitasTheme.muted,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),

                      StatusPill(estado),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );

    return widget.embedded
        ? body
        : Scaffold(
            appBar: AppBar(
              title: const Text('Mis solicitudes'),
            ),
            body: body,
          );
  }
}