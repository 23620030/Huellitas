import 'package:flutter/material.dart';

class EncabezadoPersonalizado extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  const EncabezadoPersonalizado(
      {super.key, required this.titulo, this.subtitulo});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          if (subtitulo != null) ...[
            const SizedBox(height: 4),
            Text(subtitulo!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      );
}
