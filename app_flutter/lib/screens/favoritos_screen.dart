import 'package:flutter/material.dart';
import '../widgets/estado_vacio.dart';

class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key});

  @override
  Widget build(BuildContext context) => const EstadoVacio(
        mensaje:
            'Todavía no tienes favoritos. Próximamente podrás guardar aquí las mascotas que te interesen.',
      );
}
