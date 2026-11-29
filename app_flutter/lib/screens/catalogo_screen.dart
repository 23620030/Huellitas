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

  void cargar() =>
      setState(() => future = ApiService.obtenerMascotas(buscar: buscar));

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: BuscadorPersonalizado(onChanged: (v) {
                buscar = v;
                cargar();
              })),
          Expanded(
            child: FutureBuilder<List<Mascota>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Center(child: CircularProgressIndicator());

                if (snapshot.hasError)
                  return EstadoCargaError(
                      mensaje: snapshot.error.toString(), reintentar: cargar);
                final mascotas = snapshot.data ?? [];
                if (mascotas.isEmpty)
                  return const EstadoVacio(
                      mensaje: 'No encontramos mascotas con esa búsqueda.');
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: .68,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: mascotas.length,
                  itemBuilder: (_, i) => MascotaCard(
                    mascota: mascotas[i],
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetalleMascotaScreen(mascota: mascotas[i]),
                        )),
                  ),
                );
              },
            ),
          ),
        ],
      );
}
