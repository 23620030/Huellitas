import 'package:flutter/material.dart';

class BuscadorPersonalizado extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const BuscadorPersonalizado({
    super.key,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return TextField(
      onChanged: onChanged,
      style: TextStyle(
        color: colores.onSurface,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: 'Buscar por nombre o raza',
        hintStyle: TextStyle(
          color: colores.onSurfaceVariant,
          fontSize: 13,
        ),
        prefixIcon: Icon(
          Icons.search,
          color: colores.primary,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colores.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colores.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
