import 'package:flutter/material.dart';

class EstadoBadge extends StatelessWidget {
  final String estado;
  const EstadoBadge({super.key, required this.estado});

  @override
  Widget build(BuildContext context) => Chip(
        label: Text(estado),
        visualDensity: VisualDensity.compact,
        backgroundColor: const Color(0xFFEDE5F4),
      );
}
