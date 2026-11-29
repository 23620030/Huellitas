import 'package:flutter/material.dart';
import '../models/mascota.dart';

class MascotaCard extends StatelessWidget {
  final Mascota mascota;
  final VoidCallback? onTap;

  const MascotaCard({super.key, required this.mascota, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.35,
              child: mascota.imagenUrl == null || mascota.imagenUrl!.isEmpty
                  ? const ColoredBox(
                      color: Color(0xFFEDE5F4),
                      child: Icon(Icons.pets, size: 55))
                  : Image.network(
                      mascota.imagenUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xFFEDE5F4),
                        child: Icon(Icons.pets, size: 55),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mascota.nombre,
                      style: Theme.of(context).textTheme.titleMedium),
                  Text('${mascota.categoria} • ${mascota.raza}'),
                  Text('${mascota.edad} año(s) • ${mascota.sexo}'),
                  const SizedBox(height: 6),
                  Text(mascota.estado,
                      style: const TextStyle(color: Color(0xFF8064A8))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
