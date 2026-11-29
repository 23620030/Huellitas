import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mascota.dart';
import '../providers/session_provider.dart';
import '../services/api_service.dart';
import '../widgets/barra_navegacion.dart';
import '../widgets/buscador_personalizado.dart';
import '../widgets/categoria_chip.dart';

import 'catalogo_screen.dart';
import 'detalle_mascota_screen.dart';
import 'favoritos_screen.dart';
import 'perfil_screen.dart';
import 'admin_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int indice = 0;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    final paginas = [
      _Inicio(nombre: session.nombre ?? 'Sofía'),
      const CatalogoScreen(),
      const FavoritosScreen(),
      const PerfilScreen(),
    ];

    return Scaffold(
      appBar: indice == 0
          ? AppBar(
              title: const Text(
                'Huellitas 🐾',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                if (session.rol == 'admin')
                  IconButton(
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminScreen(),
                      ),
                    ),
                  ),
              ],
            )
          : null,
      body: paginas[indice],
      bottomNavigationBar: BarraNavegacion(
        indice: indice,
        onSeleccion: (v) => setState(() => indice = v),
      ),
    );
  }
}

class _Inicio extends StatefulWidget {
  final String nombre;

  const _Inicio({required this.nombre});

  @override
  State<_Inicio> createState() => _InicioState();
}

class _InicioState extends State<_Inicio> {
  late Future<List<Mascota>> mascotasFuture;
  String buscar = '';
  String categoria = 'Todos';

  @override
  void initState() {
    super.initState();
    mascotasFuture = ApiService.obtenerMascotas();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return FutureBuilder<List<Mascota>>(
      future: mascotasFuture,
      builder: (context, snapshot) {
        final mascotas = snapshot.data ?? [];

        final filtradas = mascotas.where((m) {
          final tipo = m.categoria.toLowerCase();

          final coincideTexto =
              m.nombre.toLowerCase().contains(buscar.toLowerCase()) ||
                  m.raza.toLowerCase().contains(buscar.toLowerCase());

          final coincideCategoria = categoria == 'Todos' ||
              (categoria == 'Perros' && tipo.contains('perr')) ||
              (categoria == 'Gatos' && tipo.contains('gat'));

          return coincideTexto && coincideCategoria;
        }).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            // Saludo
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, ${widget.nombre}',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colores.primary,
                                ),
                      ),
                      const Text('Tu nuevo mejor amigo te espera'),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: colores.secondaryContainer,
                  child: Icon(Icons.person_outline, color: colores.primary),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Buscador
            BuscadorPersonalizado(
              onChanged: (valor) => setState(() => buscar = valor),
            ),

            const SizedBox(height: 20),

            // Banner de Figma
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                'assets/images/banner_huellitas.jpg',
                width: double.infinity,
                height: 120,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 16),

            // Categorías
            Text(
              '¿A quién quieres conocer?',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['Todos', 'Perros', 'Gatos'].map((tipo) {
                return CategoriaChip(
                  texto: tipo,
                  seleccionado: categoria == tipo,
                  onTap: () => setState(() => categoria = tipo),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // Mascotas
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Esperan por ti',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    // Ir al catálogo mediante la barra inferior.
                    // El botón Ver todos se puede conectar después.
                  },
                  child: const Text('Ver todos'),
                ),
              ],
            ),

            if (snapshot.connectionState == ConnectionState.waiting)
              const Center(child: CircularProgressIndicator())
            else if (snapshot.hasError)
              TextButton(
                onPressed: () => setState(
                  () => mascotasFuture = ApiService.obtenerMascotas(),
                ),
                child: const Text('Error al cargar. Reintentar'),
              )
            else if (filtradas.isEmpty)
              const Center(
                child: Text('No encontramos mascotas.'),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtradas.length > 4 ? 4 : filtradas.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final mascota = filtradas[index];
                  final esGato =
                      mascota.categoria.toLowerCase().contains('gat');

                  final imagen = esGato
                      ? 'assets/images/gato_milo.jpg'
                      : 'assets/images/perro_luna.jpg';

                  return Card(
                    clipBehavior: Clip.antiAlias,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetalleMascotaScreen(mascota: mascota),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(imagen, fit: BoxFit.cover),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: CircleAvatar(
                                    radius: 17,
                                    backgroundColor: Colors.white,
                                    child: Icon(
                                      Icons.favorite_border,
                                      color: colores.primary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mascota.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${mascota.edad} años · ${mascota.sexo}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  mascota.raza,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
