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
        title: const Text('Huellitas 🐾',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (session.rol == 'admin')
            IconButton(
              tooltip: 'Administración',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AdminScreen())),
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
        ],
      ),
      body: paginas[indice],
      bottomNavigationBar: BarraNavegacion(
          indice: indice, onSeleccion: (v) => setState(() => indice = v)),
    );
  }
}

class _Inicio extends StatelessWidget {
  final String nombre;
  const _Inicio({required this.nombre});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('¡Hola, $nombre!',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Cada mascota merece una familia que la quiera.'),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              color: const Color(0xFFEDE5F4),
              padding: const EdgeInsets.all(24),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.favorite, size: 42, color: Color(0xFF8064A8)),
                  SizedBox(height: 12),
                  Text('Adopta, no compres',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text('Conoce a tu próximo mejor amigo y cambia su historia.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('¿Qué puedes hacer?',
              style: Theme.of(context).textTheme.titleLarge),
          const ListTile(
              leading: Icon(Icons.pets),
              title: Text('Conocer mascotas disponibles')),
          const ListTile(
              leading: Icon(Icons.favorite),
              title: Text('Guardar tus favoritas')),
          const ListTile(
              leading: Icon(Icons.assignment),
              title: Text('Enviar solicitudes de adopción')),
        ],
      );
}
