
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  late Future<List<dynamic>> future;
  final Set<String> eliminando = {};

  Future<List<dynamic>> cargarFavoritos() async {
    final token = context.read<SessionProvider>().token;

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/favoritos'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('No se pudieron cargar los favoritos');
    }

    return jsonDecode(response.body) as List<dynamic>;
  }

  @override
  void initState() {
    super.initState();
    future = cargarFavoritos();
  }

  Future<void> actualizar() async {
    final nuevaCarga = cargarFavoritos();

    setState(() {
      future = nuevaCarga;
    });

    await nuevaCarga;
  }

  Future<void> quitarFavorito(dynamic mascota) async {
    final id = mascota['id']?.toString();

    if (id == null || id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró el ID de la mascota'),
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quitar de favoritos'),
        content: Text(
          '¿Quieres quitar a ${mascota['nombre'] ?? 'esta mascota'} de tus favoritos?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    setState(() => eliminando.add(id));

    try {
      final token = context.read<SessionProvider>().token;

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/favoritos/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        throw Exception('No se pudo eliminar el favorito');
      }

      if (!mounted) return;

      setState(() {
        future = cargarFavoritos();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mascota eliminada de favoritos'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => eliminando.remove(id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis favoritos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: actualizar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 42),
                    const SizedBox(height: 12),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: actualizar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Intentar de nuevo'),
                    ),
                  ],
                ),
              ),
            );
          }

          final items = snapshot.data ?? [];

          return RefreshIndicator(
            onRefresh: actualizar,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              children: [
                const Text(
                  'Mascotas que te han robado el corazón',
                  style: TextStyle(
                    color: HuellitasTheme.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 70),
                    child: Column(
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 58,
                          color: HuellitasTheme.purple,
                        ),
                        SizedBox(height: 14),
                        Text(
                          'Todavía no tienes mascotas favoritas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Explora el catálogo y guarda las que más te gusten.',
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
                  ...items.map((mascota) {
                    final nombre =
                        mascota['nombre']?.toString() ?? 'Mascota';
                    final raza = mascota['raza']?.toString() ?? '';
                    final categoria =
                        mascota['categoria']?.toString() ?? '';
                    final id = mascota['id']?.toString() ?? '';
                    final estaEliminando = eliminando.contains(id);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: const CircleAvatar(
                          backgroundColor: HuellitasTheme.pink,
                          child: Icon(
                            Icons.pets,
                            color: HuellitasTheme.purple,
                          ),
                        ),
                        title: Text(
                          nombre,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          [raza, categoria]
                              .where((dato) => dato.isNotEmpty)
                              .join(' · '),
                        ),
                        trailing: IconButton(
                          tooltip: 'Quitar de favoritos',
                          onPressed: estaEliminando || id.isEmpty
                              ? null
                              : () => quitarFavorito(mascota),
                          icon: estaEliminando
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.favorite,
                                  color: HuellitasTheme.purple,
                                ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}
