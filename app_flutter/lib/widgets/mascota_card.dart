import 'package:flutter/material.dart';
import '../models/mascota.dart';

class MascotaCard extends StatelessWidget {
  final Mascota mascota;
  final VoidCallback? onTap;
  final bool esFavorito;
  final VoidCallback? onToggleFavorito;

  const MascotaCard({
    super.key,
    required this.mascota,
    this.onTap,
    this.esFavorito = false,
    this.onToggleFavorito,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      color: colores.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.35,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  mascota.imagenUrl == null ||
                          mascota.imagenUrl!.isEmpty
                      ? const ColoredBox(
                          color: Color(0xFFEDE5F4),
                          child: Icon(Icons.pets, size: 55),
                        )
                      : Image.network(
                          mascota.imagenUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(
                            color: Color(0xFFEDE5F4),
                            child: Icon(Icons.pets, size: 55),
                          ),
                        ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 2,
                      child: IconButton(
                        onPressed: onToggleFavorito,
                        icon: Icon(
                          esFavorito
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: esFavorito
                              ? Colors.red
                              : const Color(0xFF8064A8),
                        ),
                        tooltip: esFavorito
                            ? 'Quitar de favoritos'
                            : 'Agregar a favoritos',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mascota.nombre,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('${mascota.categoria} • ${mascota.raza}'),
                  Text('${mascota.edad} año(s) • ${mascota.sexo}'),
                  const SizedBox(height: 6),
                  Text(
                    mascota.estado,
                    style: const TextStyle(
                      color: Color(0xFF8064A8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
