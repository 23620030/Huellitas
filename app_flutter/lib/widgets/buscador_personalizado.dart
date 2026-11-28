import 'package:flutter/material.dart';

class BuscadorPersonalizado extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const BuscadorPersonalizado({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    decoration: const InputDecoration(
      hintText: 'Buscar por nombre o raza',
      prefixIcon: Icon(Icons.search),
    ),
  );
}
