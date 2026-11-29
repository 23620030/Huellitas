import 'package:flutter/material.dart';

class EstadoVacio extends StatelessWidget {
  final String mensaje;
  const EstadoVacio({super.key, required this.mensaje});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.pets, size: 56, color: Color(0xFFB7A1D4)),
              const SizedBox(height: 12),
              Text(mensaje, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}
