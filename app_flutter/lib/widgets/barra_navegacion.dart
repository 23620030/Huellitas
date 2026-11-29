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
      backgroundColor: Colors.white,
      indicatorColor: colores.primary.withOpacity(0.14),
      elevation: 3,
      height: 70,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: [
        NavigationDestination(
          icon: Icon(
            Icons.home_outlined,
            color: colores.onSurfaceVariant,
          ),
          selectedIcon: Icon(
            Icons.home,
            color: colores.primary,
          ),
          label: 'Inicio',
        ),
        NavigationDestination(
          icon: Icon(
            Icons.pets_outlined,
            color: colores.onSurfaceVariant,
          ),
          selectedIcon: Icon(
            Icons.pets,
            color: colores.primary,
          ),
          label: 'Mascotas',
        ),
        NavigationDestination(
          icon: Icon(
            Icons.favorite_border,
            color: colores.onSurfaceVariant,
          ),
          selectedIcon: Icon(
            Icons.favorite,
            color: colores.primary,
          ),
          label: 'Favoritos',
        ),
        NavigationDestination(
          icon: Icon(
            Icons.person_outline,
            color: colores.onSurfaceVariant,
          ),
          selectedIcon: Icon(
            Icons.person,
            color: colores.primary,
          ),
          label: 'Perfil',
        ),
      ],
    );
  }
}
