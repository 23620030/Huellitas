import 'package:flutter/material.dart';

import '../models/mascota.dart';
import '../services/api_service.dart';
import '../widgets/mascota_card.dart';
import '../widgets/buscador_personalizado.dart';
import '../widgets/categoria_chip.dart';
import 'detalle_mascota_screen.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  late Future<List<Mascota>> mascotasFuture;

  String busqueda = '';
  String categoriaSeleccionada = 'Todos';
  String edadSeleccionada = 'Todas';
  String sexoSeleccionado = 'Todos';

  @override
  void initState() {
    super.initState();
    mascotasFuture = ApiService.obtenerMascotas();
  }

  List<Mascota> filtrarMascotas(List<Mascota> mascotas) {
    return mascotas.where((mascota) {
      final texto = busqueda.toLowerCase();

      final coincideBusqueda = mascota.nombre.toLowerCase().contains(texto) ||
          mascota.raza.toLowerCase().contains(texto);

      final categoria = mascota.categoria.toLowerCase();

      final coincideCategoria = categoriaSeleccionada == 'Todos' ||
          categoria.contains(categoriaSeleccionada.toLowerCase());

      final coincideEdad = edadSeleccionada == 'Todas' ||
          (edadSeleccionada == 'Cachorros' && mascota.edad <= 1) ||
          (edadSeleccionada == 'Adultos' &&
              mascota.edad >= 2 &&
              mascota.edad <= 7) ||
          (edadSeleccionada == 'Senior' && mascota.edad >= 8);

      final coincideSexo = sexoSeleccionado == 'Todos' ||
          mascota.sexo.toLowerCase() == sexoSeleccionado.toLowerCase();

      return coincideBusqueda &&
          coincideCategoria &&
          coincideEdad &&
          coincideSexo &&
          mascota.estado.toLowerCase() == 'disponible';
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF4EEF8),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder<List<Mascota>>(
                future: mascotasFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF8566A8),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('No se pudieron cargar las mascotas'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                mascotasFuture = ApiService.obtenerMascotas();
                              });
                            },
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    );
                  }

                  final mascotas = snapshot.data ?? [];
                  final resultado = filtrarMascotas(mascotas);

                  return Column(
                    children: [
                      // Encabezado
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    Navigator.maybePop(context);
                                  },
                                  icon: const Icon(
                                    Icons.arrow_back_ios,
                                    color: Color(0xFF8566A8),
                                    size: 20,
                                  ),
                                ),
                                const Expanded(
                                  child: Text(
                                    'Encuentra a tu amigo',
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF49365D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.only(left: 42),
                              child: Text(
                                'Adoptar es el comienzo de algo bonito',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Buscador
                            BuscadorPersonalizado(
                              onChanged: (valor) {
                                setState(() {
                                  busqueda = valor;
                                });
                              },
                            ),

                            const SizedBox(height: 14),

                            // Categorías
                            Row(
                              children: [
                                Expanded(
                                  child: CategoriaChip(
                                    texto: 'Todos',
                                    seleccionado:
                                        categoriaSeleccionada == 'Todos',
                                    onTap: () {
                                      setState(() {
                                        categoriaSeleccionada = 'Todos';
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CategoriaChip(
                                    texto: 'Perros',
                                    seleccionado:
                                        categoriaSeleccionada == 'Perro',
                                    onTap: () {
                                      setState(() {
                                        categoriaSeleccionada = 'Perro';
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CategoriaChip(
                                    texto: 'Gatos',
                                    seleccionado:
                                        categoriaSeleccionada == 'Gato',
                                    onTap: () {
                                      setState(() {
                                        categoriaSeleccionada = 'Gato';
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Filtros de edad y sexo
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: PopupMenuButton<String>(
                                      onSelected: (valor) {
                                        setState(() {
                                          edadSeleccionada = valor;
                                        });
                                      },
                                      itemBuilder: (context) => [
                                        'Todas',
                                        'Cachorros',
                                        'Adultos',
                                        'Senior',
                                      ].map((edad) {
                                        return PopupMenuItem(
                                          value: edad,
                                          child: Text(edad),
                                        );
                                      }).toList(),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          'Edad: $edadSeleccionada  ⌄',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: PopupMenuButton<String>(
                                      onSelected: (valor) {
                                        setState(() {
                                          sexoSeleccionado = valor;
                                        });
                                      },
                                      itemBuilder: (context) => [
                                        'Todos',
                                        'Hembra',
                                        'Macho',
                                      ].map((sexo) {
                                        return PopupMenuItem(
                                          value: sexo,
                                          child: Text(sexo),
                                        );
                                      }).toList(),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          'Sexo: $sexoSeleccionado  ⌄',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Contador
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${resultado.length} amigos disponibles',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF776B80),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE1F1E9),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Disponible',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF39785B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Tarjetas de mascotas
                      Expanded(
                        child: resultado.isEmpty
                            ? const Center(
                                child: Text(
                                  'No se encontraron mascotas 🐾',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : GridView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                itemCount: resultado.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.60,
                                ),
                                itemBuilder: (context, index) {
                                  final mascota = resultado[index];

                                  return MascotaCard(
                                    mascota: mascota,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DetalleMascotaScreen(
                                            mascota: mascota,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
