import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';
import '../widgets/huellitas_ui.dart';

import 'admin_screen.dart';
import 'favoritos_screen.dart';
import 'mis_solicitudes_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SessionProvider>();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Mi perfil',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: HuellitasTheme.purpleDark,
          ),
        ),

        const Padding(
          padding: EdgeInsets.only(top: 5, bottom: 18),
          child: Text(
            'Un gran corazón detrás de cada adopción',
            style: TextStyle(
              color: HuellitasTheme.muted,
              fontSize: 11,
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: HuellitasTheme.pink,
                child: Icon(
                  Icons.person_outline,
                  size: 42,
                  color: HuellitasTheme.purple,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                s.nombre ?? 'Usuario',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),

              Text(
                s.rol ?? 'Adoptante',
                style: const TextStyle(
                  color: HuellitasTheme.muted,
                  fontSize: 11,
                ),
              ),

              const SizedBox(height: 8),

              const StatusPill('Adoptante'),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'Accesos',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),

        const SizedBox(height: 8),

        _item(
          context,
          Icons.assignment_outlined,
          'Mis solicitudes',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MisSolicitudesScreen(),
              ),
            );
          },
        ),

        _item(
          context,
          Icons.favorite_border,
          'Mis favoritos',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FavoritosScreen(),
              ),
            );
          },
        ),

        if (s.rol == 'admin')
          _item(
            context,
            Icons.admin_panel_settings_outlined,
            'Panel de administración',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminScreen(),
                ),
              );
            },
          ),

        const SizedBox(height: 12),

        HButton(
          text: 'Cerrar sesión',
          outlined: true,
          onPressed: () => s.cerrarSesion(),
        ),
      ],
    );
  }
}

Widget _item(
  BuildContext context,
  IconData icon,
  String title,
  VoidCallback tap,
) {
  return Card(
    color: Colors.white,
    elevation: 0,
    child: ListTile(
      leading: Icon(
        icon,
        color: HuellitasTheme.purple,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: tap,
    ),
  );
}