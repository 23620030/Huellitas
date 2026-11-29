import 'package:flutter/material.dart';

class CategoriaChip extends StatelessWidget {
  final String texto;
  final bool seleccionado;
  final VoidCallback onTap;

  const CategoriaChip({
    super.key,
    required this.texto,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return ChoiceChip(
      label: Text(
        texto,
        style: TextStyle(
          color: seleccionado ? Colors.white : colores.primary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      selected: seleccionado,
      onSelected: (_) => onTap(),
      selectedColor: colores.primary,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: seleccionado ? colores.primary : colores.outlineVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 8,
      ),
    );
  }
}
