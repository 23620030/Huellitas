import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';
import '../widgets/huellitas_ui.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<List<dynamic>> pets;
  late Future<List<dynamic>> requests;

  String filter = 'Pendientes';

  String get token =>
      context.read<SessionProvider>().token ?? '';

  Future<List<dynamic>> loadPets() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/mascotas'),
    );

    if (r.statusCode != 200) {
      throw Exception('No se pudieron cargar mascotas');
    }

    return jsonDecode(r.body) as List<dynamic>;
  }

  Future<List<dynamic>> loadRequests() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/solicitudes'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (r.statusCode != 200) {
      throw Exception('No se pudieron cargar solicitudes');
    }

    return jsonDecode(r.body) as List<dynamic>;
  }

  @override
  void initState() {
    super.initState();

    pets = Future.value([]);
    requests = Future.value([]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          pets = loadPets();
          requests = loadRequests();
        });
      }
    });
  }

  Future<void> changeStatus(int id, String status) async {
    final r = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/solicitudes/$id/estado'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'estado': status,
      }),
    );

    if (r.statusCode != 200) {
      throw Exception('No se pudo actualizar la solicitud');
    }

    setState(() {
      requests = loadRequests();
    });
  }

  Future<void> deletePet(int id) async {
    final r = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/mascotas/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (r.statusCode != 200) {
      throw Exception('No se pudo eliminar');
    }

    setState(() {
      pets = loadPets();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administración'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Mascotas'),
              Tab(text: 'Solicitudes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _petsTab(),
            _requestsTab(),
          ],
        ),
      ),
    );
  }

  Widget _petsTab() {
    return FutureBuilder<List<dynamic>>(
      future: pets,
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (s.hasError) {
          return Center(child: Text('${s.error}'));
        }

        final list = s.data ?? [];

        final available = list
            .where((p) => p['estado'] == 'Disponible')
            .length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                _metric('${list.length}', 'Mascotas'),
                _metric('$available', 'Disponibles'),
                _metric(
                  '${list.length - available}',
                  'No disponibles',
                ),
              ],
            ),

            const SizedBox(height: 16),

            HButton(
              text: '+ Agregar mascota',
              onPressed: () => _petDialog(),
            ),

            const SizedBox(height: 12),

            ...list.map(
              (p) => Card(
                color: Colors.white,
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.pets),
                  ),
                  title: Text(p['nombre'] ?? ''),
                  subtitle: Text(
                    '${p['raza'] ?? ''} · ${p['estado'] ?? ''}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'delete') {
                        try {
                          await deletePet(
                            int.parse(p['id'].toString()),
                          );
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(content: Text('$e')),
                            );
                          }
                        }
                      } else if (v == 'edit') {
                        _petDialog(existing: p);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Editar'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Eliminar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _requestsTab() {
    return FutureBuilder<List<dynamic>>(
      future: requests,
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (s.hasError) {
          return Center(child: Text('${s.error}'));
        }

        final all = s.data ?? [];

        final list = filter == 'Pendientes'
            ? all.where((x) => x['estado'] == 'Pendiente').toList()
            : all.where((x) => x['estado'] != 'Pendiente').toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${all.where((x) => x['estado'] == 'Pendiente').length.toString().padLeft(2, '0')} solicitudes por revisar',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: HuellitasTheme.purple,
              ),
            ),

            const SizedBox(height: 14),

            Wrap(
              spacing: 8,
              children: ['Pendientes', 'Resueltas'].map((v) {
                return ChoiceChip(
                  label: Text(v),
                  selected: filter == v,
                  onSelected: (_) {
                    setState(() {
                      filter = v;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 12),

            ...list.map(
              (x) => Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        x['usuario'] ?? 'Adoptante',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        x['mascota'] ?? 'Mascota',
                        style: const TextStyle(
                          color: HuellitasTheme.muted,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          StatusPill(
                            x['estado'] ?? 'Pendiente',
                          ),

                          const Spacer(),

                          if (x['estado'] == 'Pendiente')
                            TextButton(
                              onPressed: () async {
                                try {
                                  await changeStatus(
                                    int.parse(x['id'].toString()),
                                    'Rechazada',
                                  );
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text('$e'),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: const Text('Rechazar'),
                            ),

                          if (x['estado'] == 'Pendiente')
                            FilledButton(
                              onPressed: () async {
                                try {
                                  await changeStatus(
                                    int.parse(x['id'].toString()),
                                    'Aprobada',
                                  );
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text('$e'),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: const Text('Aprobar'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _metric(String n, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 7),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              n,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: HuellitasTheme.purple,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _petDialog({
    Map<String, dynamic>? existing,
  }) async {
    final name = TextEditingController(
      text: existing?['nombre']?.toString() ?? '',
    );

    final breed = TextEditingController(
      text: existing?['raza']?.toString() ?? '',
    );

    final age = TextEditingController(
      text: existing?['edad']?.toString() ?? '0',
    );

    final desc = TextEditingController(
      text: existing?['descripcion']?.toString() ?? '',
    );

    final image = TextEditingController(
      text: existing?['imagen_url']?.toString() ?? '',
    );

    String category =
        existing?['categoria']?.toString() ?? 'Perro';

    String sex =
        existing?['sexo']?.toString() ?? 'Hembra';

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            existing == null
                ? 'Agregar mascota'
                : 'Editar mascota',
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Obligatorio';
                      }
                      return null;
                    },
                  ),

                  TextFormField(
                    controller: breed,
                    decoration: const InputDecoration(
                      labelText: 'Raza',
                    ),
                  ),

                  TextFormField(
                    controller: age,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Edad',
                    ),
                  ),

                  DropdownButtonFormField<String>(
                    value: category,
                    items: ['Perro', 'Gato'].map((v) {
                      return DropdownMenuItem(
                        value: v,
                        child: Text(v),
                      );
                    }).toList(),
                    onChanged: (v) {
                      category = v ?? 'Perro';
                    },
                    decoration: const InputDecoration(
                      labelText: 'Especie',
                    ),
                  ),

                  DropdownButtonFormField<String>(
                    value: sex,
                    items: [
                      'Hembra',
                      'Macho',
                      'No especificado',
                    ].map((v) {
                      return DropdownMenuItem(
                        value: v,
                        child: Text(v),
                      );
                    }).toList(),
                    onChanged: (v) {
                      sex = v ?? 'Hembra';
                    },
                    decoration: const InputDecoration(
                      labelText: 'Sexo',
                    ),
                  ),

                  TextFormField(
                    controller: desc,
                    decoration: const InputDecoration(
                      labelText: 'Descripción',
                    ),
                  ),

                  TextFormField(
                    controller: image,
                    decoration: const InputDecoration(
                      labelText: 'URL de fotografía',
                    ),
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),

            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                try {
                  final body = jsonEncode({
                    'nombre': name.text,
                    'categoria_id': category == 'Perro' ? 1 : 2,
                    'raza': breed.text,
                    'edad': int.tryParse(age.text) ?? 0,
                    'sexo': sex,
                    'descripcion': desc.text,
                    'imagen_url': image.text,
                    'estado': 'Disponible',
                  });

                  final headers = {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer $token',
                  };

                  final uri = Uri.parse(
                    '${ApiConfig.baseUrl}/mascotas${existing == null ? '' : '/${existing['id']}'}',
                  );

                  final r = existing == null
                      ? await http.post(
                          uri,
                          headers: headers,
                          body: body,
                        )
                      : await http.put(
                          uri,
                          headers: headers,
                          body: body,
                        );

                  if (r.statusCode !=
                      (existing == null ? 201 : 200)) {
                    throw Exception('No se pudo guardar');
                  }

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }

                  if (mounted) {
                    setState(() {
                      pets = loadPets();
                    });
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$e')),
                    );
                  }
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    name.dispose();
    breed.dispose();
    age.dispose();
    desc.dispose();
    image.dispose();
  }
}