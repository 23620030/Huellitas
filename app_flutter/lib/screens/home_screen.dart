import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../widgets/barra_navegacion.dart';
import 'catalogo_screen.dart';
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
      _Inicio(nombre: session.nombre ?? 'amigo'),
      const CatalogoScreen(),
      const FavoritosScreen(),
      const PerfilScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Huellitas 🐾',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (session.rol == 'admin')
            IconButton(
              tooltip: 'Administración',
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminScreen(),
                  ),
                );
              },
            ),
        ],
      ),
      body: paginas[indice],
      bottomNavigationBar: BarraNavegacion(
        indice: indice,
        onSeleccion: (v) => setState(() => indice = v),
      ),
    );
  }
}

class _Inicio extends StatelessWidget {
  final String nombre;

  const _Inicio({required this.nombre});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '¡Hola, $nombre! 🐾',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: colores.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        const Text('Nos alegra tenerte aquí.'),

        const SizedBox(height: 24),

        // Mensaje principal
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colores.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.favorite, size: 35, color: colores.primary),
              const SizedBox(height: 12),
              Text(
                'Adopta, no compres',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Conoce a tu próximo mejor amigo y cambia su historia.',
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Text(
          '¿Qué puedes hacer?',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const ListTile(
          leading: Icon(Icons.pets),
          title: Text('Conocer mascotas'),
          subtitle: Text('Explora perros y gatos disponibles.'),
        ),
        const ListTile(
          leading: Icon(Icons.favorite),
          title: Text('Guardar favoritas'),
          subtitle: Text('Consulta tus mascotas preferidas.'),
        ),
        const ListTile(
          leading: Icon(Icons.assignment),
          title: Text('Solicitar adopción'),
          subtitle: Text('Envía una solicitud de adopción.'),
        ),

        const SizedBox(height: 16),

        const Text(
          'Adoptar es brindar una segunda oportunidad llena de amor.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
