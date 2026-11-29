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
        title: Row(
          children: [
            Icon(
              Icons.pets,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'Huellitas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          if (session.rol == 'admin')
            IconButton(
              tooltip: 'Administración',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.admin_panel_settings_outlined),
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
        Text(
          'Nos alegra tenerte aquí.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colores.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 24),

        // Tarjeta principal
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colores.primaryContainer,
                colores.secondaryContainer,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.75),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite,
                  size: 32,
                  color: colores.primary,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Adopta, no compres',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colores.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                'Conoce a tu próximo mejor amigo y cambia su historia. '
                '¡Hay una huellita esperando por ti!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colores.onPrimaryContainer,
                      height: 1.5,
                    ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        Text(
          '¿Qué puedes hacer?',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 14),

        _OpcionInicio(
          icono: Icons.pets,
          titulo: 'Conocer mascotas',
          descripcion: 'Explora perros y gatos disponibles para adopción.',
          color: colores.primary,
        ),
        const SizedBox(height: 12),
        _OpcionInicio(
          icono: Icons.favorite,
          titulo: 'Guardar favoritas',
          descripcion: 'Consulta las mascotas que más te gustan.',
          color: Colors.pink.shade400,
        ),
        const SizedBox(height: 12),
        _OpcionInicio(
          icono: Icons.assignment_outlined,
          titulo: 'Solicitar adopción',
          descripcion: 'Envía una solicitud para darle un hogar.',
          color: Colors.teal,
        ),

        const SizedBox(height: 24),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colores.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colores.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(
                Icons.volunteer_activism,
                color: colores.primary,
                size: 30,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Adoptar es brindar una segunda oportunidad llena de amor.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OpcionInicio extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final Color color;

  const _OpcionInicio({
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icono,
              color: color,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  descripcion,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
