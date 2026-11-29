import 'package:flutter/material.dart';

class EncabezadoPersonalizado extends StatelessWidget {
  final String titulo;
  final String? subtitulo;

  const EncabezadoPersonalizado({
    super.key,
    required this.titulo,
    this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colores.primary,
                fontWeight: FontWeight.bold,
                fontSize: 23,
                letterSpacing: 0.2,
              ),
        ),
        if (subtitulo != null && subtitulo!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subtitulo!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colores.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.4,
                ),
          ),
        ],
      ],
    );
  }
}
