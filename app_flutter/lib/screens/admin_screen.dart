import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';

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

  Future<void> refreshPets() async {
    final nuevaCarga = loadPets();

    setState(() {
      pets = nuevaCarga;
    });

    await nuevaCarga;
  }

  Future<void> refreshRequests() async {
    final nuevaCarga = loadRequests();

    setState(() {
      requests = nuevaCarga;
    });

    await nuevaCarga;
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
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

    if (mounted) {
      setState(() {
        requests = loadRequests();
      });

      showMessage('Solicitud actualizada correctamente');
    }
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

    if (mounted) {
      setState(() {
        pets = loadPets();
      });

      showMessage('Mascota eliminada correctamente');
    }
  }

  Future<void> confirmDelete(Map<String, dynamic> pet) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar mascota'),
          content: Text(
            '¿Estás seguro de eliminar a ${pet['nombre'] ?? 'esta mascota'}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await deletePet(int.parse(pet['id'].toString()));
      } catch (e) {
        showMessage('$e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: HuellitasTheme.fondo,
        appBar: AppBar(
          title: const Text('Administración'),
          centerTitle: true,
          bottom: const TabBar(
            indicatorWeight: 3,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
            tabs: [
              Tab(
                icon: Icon(Icons.pets_rounded),
                text: 'Mascotas',
              ),
              Tab(
                icon: Icon(Icons.assignment_outlined),
                text: 'Solicitudes',
              ),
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
            child: CircularProgressIndicator(
              color: HuellitasTheme.morado,
            ),
          );
        }

        if (s.hasError) {
          return _errorState(
            '${s.error}',
            refreshPets,
          );
        }

        final list = s.data ?? [];

        final available = list
            .where((p) => p['estado'] == 'Disponible')
            .length;

        return RefreshIndicator(
          color: HuellitasTheme.morado,
          onRefresh: refreshPets,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            children: [
              _sectionHeader(
                'Control de mascotas',
                'Administra los peluditos disponibles para adopción.',
                Icons.pets_rounded,
              ),

              const SizedBox(height: 18),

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

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () => _petDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Agregar mascota',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: HuellitasTheme.morado,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Listado de mascotas',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 12),

              if (list.isEmpty)
                _emptyState(
                  Icons.pets_outlined,
                  'No hay mascotas registradas',
                  'Agrega una mascota para comenzar.',
                )
              else
                ...list.map((p) => _petCard(p)),
            ],
          ),
        );
      },
    );
  }

  Widget _petCard(dynamic p) {
    final nombre = p['nombre']?.toString() ?? 'Mascota';
    final raza = p['raza']?.toString() ?? '';
    final estado = p['estado']?.toString() ?? 'Sin estado';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFEDE5F4),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 7,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFEDE5F4),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.pets_rounded,
            color: HuellitasTheme.morado,
          ),
        ),
        title: Text(
          nombre,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                raza.isEmpty ? estado : '$raza · $estado',
                style: const TextStyle(
                  fontSize: 11,
                  color: HuellitasTheme.textoSecundario,
                ),
              ),
              const SizedBox(height: 5),
              StatusPill(estado),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          tooltip: 'Opciones',
          icon: const Icon(
            Icons.more_vert,
            color: HuellitasTheme.morado,
          ),
          onSelected: (v) {
            if (v == 'edit') {
              _petDialog(existing: Map<String, dynamic>.from(p));
            } else if (v == 'delete') {
              confirmDelete(Map<String, dynamic>.from(p));
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 19),
                  SizedBox(width: 9),
                  Text('Editar'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline,
                    size: 19,
                    color: Colors.red,
                  ),
                  SizedBox(width: 9),
                  Text('Eliminar'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _requestsTab() {
    return FutureBuilder<List<dynamic>>(
      future: requests,
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: HuellitasTheme.morado,
            ),
          );
        }

        if (s.hasError) {
          return _errorState(
            '${s.error}',
            refreshRequests,
          );
        }

        final all = s.data ?? [];

        final pending = all
            .where((x) => x['estado'] == 'Pendiente')
            .length;

        final list = filter == 'Pendientes'
            ? all.where((x) => x['estado'] == 'Pendiente').toList()
            : all.where((x) => x['estado'] != 'Pendiente').toList();

        return RefreshIndicator(
          color: HuellitasTheme.morado,
          onRefresh: refreshRequests,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            children: [
              _sectionHeader(
                'Solicitudes de adopción',
                'Revisa y gestiona las solicitudes recibidas.',
                Icons.assignment_rounded,
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE5F4),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.pending_actions_rounded,
                      size: 32,
                      color: HuellitasTheme.morado,
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pending.toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: HuellitasTheme.morado,
                            ),
                          ),
                          const Text(
                            'Solicitudes por revisar',
                            style: TextStyle(
                              fontSize: 11,
                              color: HuellitasTheme.textoSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Wrap(
                spacing: 9,
                children: ['Pendientes', 'Resueltas'].map((v) {
                  return ChoiceChip(
                    label: Text(v),
                    selected: filter == v,
                    selectedColor: HuellitasTheme.rosa,
                    onSelected: (_) {
                      setState(() {
                        filter = v;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              if (list.isEmpty)
                _emptyState(
                  Icons.assignment_outlined,
                  filter == 'Pendientes'
                      ? 'No hay solicitudes pendientes'
                      : 'Todavía no hay solicitudes resueltas',
                  'Las solicitudes aparecerán aquí cuando estén disponibles.',
                )
              else
                ...list.map((x) => _requestCard(x)),
            ],
          ),
        );
      },
    );
  }

  Widget _requestCard(dynamic x) {
    final estado = x['estado']?.toString() ?? 'Pendiente';
    final usuario = x['usuario']?.toString() ?? 'Adoptante';
    final mascota = x['mascota']?.toString() ?? 'Mascota';
    final pendiente = estado == 'Pendiente';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFEDE5F4),
        ),
        boxShadow: [
          BoxShadow(
            color: HuellitasTheme.morado.withValues(alpha: 0.04),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFEDE5F4),
                child: Icon(
                  Icons.person_outline,
                  color: HuellitasTheme.morado,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  usuario,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              StatusPill(estado),
            ],
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F5FA),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.pets_rounded,
                  color: HuellitasTheme.morado,
                  size: 19,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    mascota,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showRequestDetails(x),
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Ver detalles'),
            ),
          ),

          if (pendiente) ...[
            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      try {
                        await changeStatus(
                          int.parse(x['id'].toString()),
                          'Rechazada',
                        );
                      } catch (e) {
                        showMessage('$e');
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text('Rechazar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      try {
                        await changeStatus(
                          int.parse(x['id'].toString()),
                          'Aprobada',
                        );
                      } catch (e) {
                        showMessage('$e');
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: HuellitasTheme.morado,
                    ),
                    child: const Text('Aprobar'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showRequestDetails(dynamic request) {
    final estado = request['estado']?.toString() ?? 'Pendiente';
    final usuario = request['usuario']?.toString() ?? 'No disponible';
    final mascota = request['mascota']?.toString() ?? 'No disponible';
    final motivo = request['motivo']?.toString() ?? 'Sin motivo registrado';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Detalles de solicitud',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailItem(
                'Número de solicitud',
                request['id']?.toString() ?? 'No disponible',
              ),
              _detailItem('Adoptante', usuario),
              _detailItem('Mascota', mascota),
              _detailItem('Estado', estado),
              _detailItem('Motivo de adopción', motivo),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _detailItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: HuellitasTheme.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(
    String title,
    String description,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFEDE5F4),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: HuellitasTheme.morado,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 11,
                  color: HuellitasTheme.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metric(String n, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 7),
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFEDE5F4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              n,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: HuellitasTheme.morado,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: HuellitasTheme.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(
    IconData icon,
    String title,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Column(
        children: [
          Icon(
            icon,
            size: 52,
            color: HuellitasTheme.morado,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: HuellitasTheme.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorState(
    String error,
    Future<void> Function() retry,
  ) {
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
            const SizedBox(height: 13),
            const Text(
              'No pudimos cargar la información',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: HuellitasTheme.textoSecundario,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Intentar de nuevo'),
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
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(
                existing == null
                    ? 'Agregar mascota'
                    : 'Editar mascota',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _formField(
                          controller: name,
                          label: 'Nombre',
                          icon: Icons.pets_outlined,
                          required: true,
                        ),

                        _formField(
                          controller: breed,
                          label: 'Raza',
                          icon: Icons.category_outlined,
                        ),

                        _formField(
                          controller: age,
                          label: 'Edad',
                          icon: Icons.cake_outlined,
                          keyboard: TextInputType.number,
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: category,
                          decoration: const InputDecoration(
                            labelText: 'Especie',
                            prefixIcon: Icon(Icons.pets),
                          ),
                          items: ['Perro', 'Gato'].map((v) {
                            return DropdownMenuItem(
                              value: v,
                              child: Text(v),
                            );
                          }).toList(),
                          onChanged: (v) {
                            setDialogState(() {
                              category = v ?? 'Perro';
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: sex,
                          decoration: const InputDecoration(
                            labelText: 'Sexo',
                            prefixIcon: Icon(Icons.wc_outlined),
                          ),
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
                            setDialogState(() {
                              sex = v ?? 'Hembra';
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        _formField(
                          controller: desc,
                          label: 'Descripción',
                          icon: Icons.description_outlined,
                          maxLines: 3,
                        ),

                        _formField(
                          controller: image,
                          label: 'URL de fotografía',
                          icon: Icons.image_outlined,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),

                FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    try {
                      final body = jsonEncode({
                        'nombre': name.text.trim(),
                        'categoria_id': category == 'Perro' ? 1 : 2,
                        'raza': breed.text.trim(),
                        'edad': int.tryParse(age.text) ?? 0,
                        'sexo': sex,
                        'descripcion': desc.text.trim(),
                        'imagen_url': image.text.trim(),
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

                        showMessage(
                          existing == null
                              ? 'Mascota agregada correctamente'
                              : 'Mascota actualizada correctamente',
                        );
                      }
                    } catch (e) {
                      showMessage('$e');
                    }
                  },
                  label: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    name.dispose();
    breed.dispose();
    age.dispose();
    desc.dispose();
    image.dispose();
  }

  Widget _formField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboard,
    int maxLines = 1,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          alignLabelWithHint: maxLines > 1,
        ),
        validator: required
            ? (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Este campo es obligatorio';
                }
                return null;
              }
            : null,
      ),
    );
  }
}

/// Etiqueta visual para mostrar el estado de una mascota o solicitud.
class StatusPill extends StatelessWidget {
  final String estado;

  const StatusPill(this.estado, {super.key});

  @override
  Widget build(BuildContext context) {
    late final Color colorFondo;
    late final Color colorTexto;

    switch (estado.toLowerCase()) {
      case 'aprobada':
      case 'disponible':
        colorFondo = HuellitasTheme.verde;
        colorTexto = HuellitasTheme.verdeTexto;
        break;
      case 'rechazada':
        colorFondo = HuellitasTheme.rechazada;
        colorTexto = Colors.red.shade700;
        break;
      case 'pendiente':
        colorFondo = HuellitasTheme.pendiente;
        colorTexto = Colors.orange.shade800;
        break;
      default:
        colorFondo = HuellitasTheme.fondo;
        colorTexto = HuellitasTheme.textoSecundario;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        estado,
        style: TextStyle(
          color: colorTexto,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
