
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
    final session = context.watch<SessionProvider>();
    final esAdmin = session.rol == 'admin';
    final nombre = session.nombre?.trim().isNotEmpty == true
        ? session.nombre!.trim()
        : 'Usuario de Huellitas';

    final inicial = nombre[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: HuellitasTheme.border),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: HuellitasTheme.pink,
                  child: Text(
                    inicial,
                    style: const TextStyle(
                      color: HuellitasTheme.purple,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  nombre,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                StatusPill(
                  label: esAdmin ? 'Administrador' : 'Adoptante',
                ),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 8),
                _datoPerfil(
                  icon: Icons.person_outline,
                  titulo: 'Nombre',
                  valor: nombre,
                ),
                const SizedBox(height: 14),
                _datoPerfil(
                  icon: Icons.badge_outlined,
                  titulo: 'Tipo de cuenta',
                  valor: esAdmin ? 'Administrador' : 'Adoptante',
                ),
                const SizedBox(height: 14),
                _datoPerfil(
                  icon: Icons.verified_user_outlined,
                  titulo: 'Estado de sesión',
                  valor: 'Sesión activa',
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'Mi actividad',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _opcion(
            context,
            icon: Icons.assignment_outlined,
            titulo: 'Mis solicitudes',
            descripcion: 'Consulta el estado de tus adopciones',
            destino: const MisSolicitudesScreen(),
          ),
          const SizedBox(height: 10),
          _opcion(
            context,
            icon: Icons.favorite_border,
            titulo: 'Mis favoritos',
            descripcion: 'Revisa las mascotas que guardaste',
            destino: const FavoritosScreen(),
          ),
          if (esAdmin) ...[
            const SizedBox(height: 10),
            _opcion(
              context,
              icon: Icons.admin_panel_settings_outlined,
              titulo: 'Panel de administración',
              descripcion: 'Administra mascotas y solicitudes',
              destino: const AdminScreen(),
            ),
          ],
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final confirmar = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Cerrar sesión'),
                    content: const Text(
                      '¿Estás seguro de que deseas cerrar sesión?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(dialogContext, false),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        onPressed: () =>
                            Navigator.pop(dialogContext, true),
                        child: const Text('Cerrar sesión'),
                      ),
                    ],
                  ),
                );

                if (confirmar == true && context.mounted) {
                  await context.read<SessionProvider>().cerrarSesion();
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 15),
                side: const BorderSide(color: Colors.redAccent),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _datoPerfil({
    required IconData icon,
    required String titulo,
    required String valor,
  }) {
    return Row(
      children: [
        Icon(icon, color: HuellitasTheme.purple),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  color: HuellitasTheme.muted,
                  fontSize: 12,
                ),
              ),
              Text(
                valor,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _opcion(
    BuildContext context, {
    required IconData icon,
    required String titulo,
    required String descripcion,
    required Widget destino,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: HuellitasTheme.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 7,
        ),
        leading: CircleAvatar(
          backgroundColor: HuellitasTheme.pink,
          child: Icon(icon, color: HuellitasTheme.purple),
        ),
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(descripcion),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => destino),
          );
        },
      ),
    );
  }
}
