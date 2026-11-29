import 'package:flutter/material.dart';
import '../models/mascota.dart';
import '../services/api_service.dart';
import '../widgets/buscador_personalizado.dart';
import '../widgets/mascota_card.dart';
import '../widgets/estado_carga_error.dart';
import '../widgets/estado_vacio.dart';
import 'detalle_mascota_screen.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  late Future<List<Mascota>> future;
  String buscar = '';

  @override
  void initState() {
    super.initState();
    future = ApiService.obtenerMascotas();
  }

  void cargar() {
    setState(() {
      future = ApiService.obtenerMascotas(buscar: buscar);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Encuentra a tu compañero',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colores.primary,
                    ),
              ),
              const SizedBox(height: 5),
              Text(
                'Conoce a las mascotas que buscan un hogar.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colores.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              BuscadorPersonalizado(
                onChanged: (v) {
                  buscar = v;
                  cargar();
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Mascota>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return EstadoCargaError(
                  mensaje: snapshot.error.toString(),
                  reintentar: cargar,
                );
              }

              final mascotas = snapshot.data ?? [];

              if (mascotas.isEmpty) {
                return const EstadoVacio(
                  mensaje: 'No encontramos mascotas con esa búsqueda.',
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.pets,
                          color: colores.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${mascotas.length} mascota(s) encontrada(s)',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: .68,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: mascotas.length,
                      itemBuilder: (context, i) {
                        return MascotaCard(
                          mascota: mascotas[i],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetalleMascotaScreen(
                                  mascota: mascotas[i],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
