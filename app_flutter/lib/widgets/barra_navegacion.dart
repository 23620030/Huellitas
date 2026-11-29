import 'package:flutter/material.dart';

class BarraNavegacion extends StatelessWidget {
  final int indice;
  final ValueChanged<int> onSeleccion;

  const BarraNavegacion({
    super.key,
    required this.indice,
    required this.onSeleccion,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return NavigationBar(
      selectedIndex: indice,
      onDestinationSelected: onSeleccion,
      backgroundColor: colores.surface,
      indicatorColor: colores.primaryContainer,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(Icons.pets_outlined),
          selectedIcon: Icon(Icons.pets),
          label: 'Mascotas',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Favoritos',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
    );
  }
}
