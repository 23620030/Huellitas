import 'package:flutter/material.dart';
import '../models/mascota.dart';
import '../widgets/estado_badge.dart';
import 'solicitud_screen.dart';

class DetalleMascotaScreen extends StatelessWidget {
  final Mascota mascota;

  const DetalleMascotaScreen({
    super.key,
    required this.mascota,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(mascota.nombre),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Imagen de la mascota
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: mascota.imagenUrl == null || mascota.imagenUrl!.isEmpty
                ? Container(
                    height: 230,
                    color: colores.primaryContainer,
                    child: Icon(Icons.pets, size: 70, color: colores.primary),
                  )
                : Image.network(
                    mascota.imagenUrl!,
                    height: 230,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 230,
                      color: colores.primaryContainer,
                      child: Icon(Icons.pets, size: 70, color: colores.primary),
                    ),
                  ),
          ),

          const SizedBox(height: 18),

          // Nombre y estado
          Text(
            mascota.nombre,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colores.primary,
                ),
          ),

          const SizedBox(height: 8),
          EstadoBadge(estado: mascota.estado),

          const SizedBox(height: 18),

          // Información
          Text(
            'Información de la mascota',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 10),
          Text('Categoría: ${mascota.categoria}'),
          Text('Raza: ${mascota.raza}'),
          Text('Edad: ${mascota.edad} año(s)'),
          Text('Sexo: ${mascota.sexo}'),

          const SizedBox(height: 20),

          // Descripción
          Text(
            'Descripción',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 8),
          Text(
            mascota.descripcion.isEmpty
                ? 'No hay una descripción disponible.'
                : mascota.descripcion,
          ),

          const SizedBox(height: 24),

          // Botón de adopción
          if (mascota.estado == 'Disponible')
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SolicitudScreen(mascota: mascota),
                  ),
                );
              },
              icon: const Icon(Icons.favorite),
              label: const Text('Solicitar adopción'),
            ),
        ],
      ),
    );
  }
}
