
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
    final esAdmin = s.rol == 'admin';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      children: [
        const Text(
          'Mi perfil',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: HuellitasTheme.purpleDark,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Un gran corazón detrás de cada adopción',
          style: TextStyle(
            color: HuellitasTheme.muted,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 23),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 25,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFF0E8F7),
                Color(0xFFF9EDF3),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFE8DDEC),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: HuellitasTheme.purple.withValues(alpha: 0.10),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const CircleAvatar(
                  radius: 43,
                  backgroundColor: HuellitasTheme.pink,
                  child: Icon(
                    Icons.person_rounded,
                    size: 44,
                    color: HuellitasTheme.purple,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Text(
                s.nombre ?? 'Usuario',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: HuellitasTheme.purpleDark,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                s.rol ?? 'Adoptante',
                style: const TextStyle(
                  color: HuellitasTheme.muted,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 13),

              StatusPill(esAdmin ? 'Administrador' : 'Adoptante'),
            ],
          ),
        ),

        const SizedBox(height: 27),

        const Text(
          'Mi actividad',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 12),

        _item(
          context,
          Icons.assignment_outlined,
          'Mis solicitudes',
          'Consulta el estado de tus adopciones',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MisSolicitudesScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 10),

        _item(
          context,
          Icons.favorite_border_rounded,
          'Mis favoritos',
          'Encuentra las mascotas que guardaste',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const FavoritosScreen(),
              ),
            );
          },
        ),

        if (esAdmin) ...[
          const SizedBox(height: 25),

          const Text(
            'Administración',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 12),

          _item(
            context,
            Icons.admin_panel_settings_outlined,
            'Panel de administración',
            'Gestiona mascotas y solicitudes',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminScreen(),
                ),
              );
            },
          ),
        ],

        const SizedBox(height: 28),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: const Color(0xFFEDE5F4),
            ),
          ),
          child: Column(
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.pets_rounded,
                    color: HuellitasTheme.purple,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Gracias por formar parte de Huellitas',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              HButton(
                text: 'Cerrar sesión',
                outlined: true,
                onPressed: () => s.cerrarSesion(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget _item(
  BuildContext context,
  IconData icon,
  String title,
  String description,
  VoidCallback tap,
) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: const Color(0xFFEDE5F4),
      ),
      boxShadow: [
        BoxShadow(
          color: HuellitasTheme.purple.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFEDE5F4),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(
          icon,
          color: HuellitasTheme.purple,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          description,
          style: const TextStyle(
            fontSize: 10,
            color: HuellitasTheme.muted,
          ),
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: HuellitasTheme.muted,
      ),
      onTap: tap,
    ),
  );
}
