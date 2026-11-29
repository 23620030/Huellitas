import 'package:flutter/material.dart';

class EstadoCargaError extends StatelessWidget {
  final String mensaje;
  final VoidCallback? reintentar;
  const EstadoCargaError({super.key, required this.mensaje, this.reintentar});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              Text(mensaje, textAlign: TextAlign.center),
              if (reintentar != null)
                TextButton(
                    onPressed: reintentar, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
}
