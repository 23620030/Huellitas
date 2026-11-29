
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';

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

  bool actualizando = false;

  Future<List<dynamic>> cargar() async {
    final token = context.read<SessionProvider>().token;

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/solicitudes'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'No se pudieron cargar las solicitudes',
      );
    }

    return jsonDecode(response.body) as List<dynamic>;
  }

  @override
  void initState() {
    super.initState();
    future = cargar();
  }

  Future<void> actualizar() async {
    if (actualizando) return;

    setState(() {
      actualizando = true;
    });

    final nuevaCarga = cargar();

    setState(() {
      future = nuevaCarga;
    });

    try {
      await nuevaCarga;
    } catch (_) {
      // FutureBuilder mostrará el error.
    } finally {
      if (mounted) {
        setState(() {
          actualizando = false;
        });
      }
    }
  }

  Color colorEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'aprobada':
        return HuellitasTheme.verdeTexto;
      case 'rechazada':
        return Colors.red;
      default:
        return HuellitasTheme.morado;
    }
  }

  IconData iconoEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'aprobada':
        return Icons.check_circle_outline;
      case 'rechazada':
        return Icons.cancel_outlined;
      default:
        return Icons.schedule_outlined;
    }
  }

  Widget tarjetaSolicitud(dynamic item) {
    final estado =
        item['estado']?.toString() ?? 'Pendiente';

    final mascota =
        item['mascota']?.toString() ?? 'Mascota';

    final id = item['id']?.toString() ?? '';
    final fecha = item['fecha']?.toString() ?? '';

    final color = colorEstado(estado);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: HuellitasTheme.blanco,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: HuellitasTheme.borde,
        ),
        boxShadow: [
          BoxShadow(
            color: HuellitasTheme.morado.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: HuellitasTheme.fondo,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.pets,
                  size: 27,
                  color: HuellitasTheme.morado,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mascota,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: HuellitasTheme.moradoOscuro,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Solicitud #$id',
                      style: const TextStyle(
                        fontSize: 11,
                        color: HuellitasTheme.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.favorite,
                color: HuellitasTheme.rosa,
                size: 21,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(
            color: HuellitasTheme.borde,
            height: 1,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 17,
                color: HuellitasTheme.textoSecundario,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Estado de tu solicitud',
                  style: TextStyle(
                    fontSize: 11,
                    color: HuellitasTheme.textoSecundario,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      iconoEstado(estado),
                      size: 14,
                      color: color,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      estado,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (fecha.isNotEmpty) ...[
            const SizedBox(height: 13),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: HuellitasTheme.textoSecundario,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Fecha: $fecha',
                    style: const TextStyle(
                      fontSize: 11,
                      color: HuellitasTheme.textoSecundario,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: HuellitasTheme.morado,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 45,
                    color: HuellitasTheme.morado,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed:
                        actualizando ? null : actualizar,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final items = snapshot.data ?? [];

        return RefreshIndicator(
          color: HuellitasTheme.morado,
          onRefresh: actualizar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Cada solicitud, una nueva posibilidad',
                style: TextStyle(
                  color: HuellitasTheme.textoSecundario,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 20),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 65,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.assignment_outlined,
                        size: 60,
                        color: HuellitasTheme.morado,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Aún no has enviado solicitudes.',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: HuellitasTheme.moradoOscuro,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Cuando solicites adoptar una mascota, aparecerá aquí.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: HuellitasTheme.textoSecundario,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tus solicitudes',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: HuellitasTheme.moradoOscuro,
                        ),
                      ),
                    ),
                    Text(
                      '${items.length} ${items.length == 1 ? 'solicitud' : 'solicitudes'}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: HuellitasTheme.textoSecundario,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...items.map(tarjetaSolicitud),
              ],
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
            onPressed:
                actualizando ? null : actualizar,
            tooltip: 'Actualizar solicitudes',
            icon: actualizando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
    );
  }
}
