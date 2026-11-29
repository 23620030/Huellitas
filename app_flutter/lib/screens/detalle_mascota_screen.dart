import 'package:flutter/material.dart';
import '../models/mascota.dart';
import '../widgets/estado_badge.dart';
import 'solicitud_screen.dart';

class DetalleMascotaScreen extends StatelessWidget {
  final Mascota mascota;
  const DetalleMascotaScreen({super.key, required this.mascota});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(mascota.nombre)),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: mascota.imagenUrl == null
                  ? const SizedBox(
                      height: 230,
                      child: ColoredBox(
                          color: Color(0xFFEDE5F4),
                          child: Icon(Icons.pets, size: 70)))
                  : Image.network(mascota.imagenUrl!,
                      height: 230,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(
                          height: 230, child: Icon(Icons.pets, size: 70))),
            ),
            const SizedBox(height: 18),
            Text(mascota.nombre,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            EstadoBadge(estado: mascota.estado),
            const SizedBox(height: 12),
            Text('${mascota.categoria} • ${mascota.raza}'),
            Text('${mascota.edad} año(s) • ${mascota.sexo}'),
            const SizedBox(height: 16),
            Text(mascota.descripcion),
            const SizedBox(height: 24),
            if (mascota.estado == 'Disponible')
              FilledButton.icon(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SolicitudScreen(mascota: mascota),
                    )),
                icon: const Icon(Icons.favorite),
                label: const Text('Solicitar adopción'),
              ),
          ],
        ),
      );
}
