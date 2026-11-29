import 'package:flutter/material.dart';
import '../models/mascota.dart';
import 'solicitud_screen.dart';

class DetalleMascotaScreen extends StatelessWidget {
  final Mascota mascota;

  const DetalleMascotaScreen({
    super.key,
    required this.mascota,
  });

  @override
  Widget build(BuildContext context) {
    final morado = const Color(0xFF8566A8);
    final lavanda = const Color(0xFFF4EEF8);

    return Scaffold(
      backgroundColor: lavanda,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Fotografía
                    Stack(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 340,
                          child: mascota.imagenUrl != null &&
                                  mascota.imagenUrl!.isNotEmpty
                              ? Image.network(
                                  mascota.imagenUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _imagenLocal(),
                                )
                              : _imagenLocal(),
                        ),
                        Positioned(
                          top: 18,
                          left: 18,
                          child: _botonCircular(
                            Icons.arrow_back,
                            () => Navigator.pop(context),
                          ),
                        ),
                        Positioned(
                          top: 18,
                          right: 18,
                          child: _botonCircular(
                            Icons.favorite_border,
                            () {},
                          ),
                        ),
                      ],
                    ),

                    // Información
                    Transform.translate(
                      offset: const Offset(0, -22),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(22, 25, 22, 30),
                        decoration: BoxDecoration(
                          color: lavanda,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(30),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    mascota.nombre,
                                    style: const TextStyle(
                                      fontSize: 27,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF49365D),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE1F1E9),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    mascota.estado,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF39785B),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 5),

                            Text(
                              '${mascota.raza} • ${mascota.categoria}',
                              style: const TextStyle(
                                color: Color(0xFF81768A),
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 22),

                            // Edad, sexo y tamaño
                            Row(
                              children: [
                                _dato('${mascota.edad} años', 'Edad'),
                                const SizedBox(width: 10),
                                _dato(mascota.sexo, 'Sexo'),
                                const SizedBox(width: 10),
                                _dato('Mediana', 'Tamaño'),
                              ],
                            ),

                            const SizedBox(height: 28),

                            const Text(
                              'Una compañía muy especial',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF49365D),
                              ),
                            ),

                            const SizedBox(height: 12),

                            Text(
                              mascota.descripcion.isNotEmpty
                                  ? mascota.descripcion
                                  : 'Conoce a ${mascota.nombre} y descubre '
                                      'todo el cariño que tiene para ofrecer.',
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: Color(0xFF81768A),
                              ),
                            ),

                            const SizedBox(height: 22),

                            const Text(
                              'Vacunada  •  Esterilizada  •  Desparasitada',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF39785B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Botón inferior
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
              color: Colors.white,
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: morado,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      onPressed: mascota.estado.toLowerCase() == 'disponible'
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SolicitudScreen(
                                    mascota: mascota,
                                  ),
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        'Quiero adoptar a ${mascota.nombre}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Un compromiso para toda la vida',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF81768A),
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

  Widget _imagenLocal() {
    final esGato = mascota.categoria.toLowerCase().contains('gato');

    return Image.asset(
      esGato ? 'assets/images/gato_milo.jpg' : 'assets/images/perro_luna.jpg',
      fit: BoxFit.cover,
    );
  }

  Widget _botonCircular(IconData icono, VoidCallback accion) {
    return CircleAvatar(
      backgroundColor: Colors.white,
      child: IconButton(
        onPressed: accion,
        icon: Icon(
          icono,
          color: const Color(0xFF8566A8),
        ),
      ),
    );
  }

  Widget _dato(String valor, String etiqueta) {
    return Expanded(
      child: Container(
        height: 68,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              valor,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF49365D),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              etiqueta,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF81768A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
