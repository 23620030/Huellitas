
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

  Widget tarjetaFavorito(dynamic mascota) {
    final nombre = mascota['nombre']?.toString() ?? 'Mascota';
    final raza = mascota['raza']?.toString() ?? '';
    final categoria = mascota['categoria']?.toString() ?? '';
    final id = mascota['id']?.toString() ?? '';
    final estaEliminando = eliminando.contains(id);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: HuellitasTheme.pink.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: HuellitasTheme.purple.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: HuellitasTheme.pink.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.pets,
                size: 30,
                color: HuellitasTheme.purple,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: HuellitasTheme.darkPurple,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (raza.isNotEmpty)
                    Text(
                      raza,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HuellitasTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  if (categoria.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: HuellitasTheme.purple.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        categoria,
                        style: const TextStyle(
                          color: HuellitasTheme.purple,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Quitar de favoritos',
              onPressed: estaEliminando || id.isEmpty
                  ? null
                  : () => quitarFavorito(mascota),
              icon: estaEliminando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.favorite,
                      color: HuellitasTheme.purple,
                      size: 25,
                    ),
            ),
          ],
        ),
      ),
    );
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
            return const Center(
              child: CircularProgressIndicator(),
            );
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
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: HuellitasTheme.pink.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.favorite,
                        color: HuellitasTheme.purple,
                        size: 30,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tus mascotas favoritas',
                              style: TextStyle(
                                color: HuellitasTheme.darkPurple,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Guarda aquí a los peluditos que te han robado el corazón.',
                              style: TextStyle(
                                color: HuellitasTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Mi lista de favoritos',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: HuellitasTheme.darkPurple,
                        ),
                      ),
                    ),
                    Text(
                      '${items.length} ${items.length == 1 ? 'mascota' : 'mascotas'}',
                      style: const TextStyle(
                        color: HuellitasTheme.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 55),
                    child: Column(
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 65,
                          color: HuellitasTheme.purple.withValues(alpha: 0.7),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Todavía no tienes mascotas favoritas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: HuellitasTheme.darkPurple,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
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
                  ...items.map(tarjetaFavorito),
              ],
            ),
          );
        },
      ),
    );
  }
}
