
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../theme/huellitas_theme.dart';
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

    final correo = session.correo?.trim().isNotEmpty == true
        ? session.correo!.trim()
        : 'Correo no disponible';

    final inicial = nombre[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFEDE3F5),
                  Color(0xFFF8EFF8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: HuellitasTheme.borde,
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: HuellitasTheme.blanco,
                    boxShadow: [
                      BoxShadow(
                        color: HuellitasTheme.morado.withValues(
                          alpha: 0.15,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 43,
                    backgroundColor: HuellitasTheme.rosa,
                    child: Text(
                      inicial,
                      style: const TextStyle(
                        color: HuellitasTheme.morado,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  nombre,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: HuellitasTheme.moradoOscuro,
                  ),
                ),
                const SizedBox(height: 10),
                StatusPill(
                  label: esAdmin ? 'Administrador' : 'Adoptante',
                ),
                const SizedBox(height: 18),
                const Divider(
                  color: HuellitasTheme.borde,
                ),
                const SizedBox(height: 8),

                _datoPerfil(
                  icon: Icons.person_outline,
                  titulo: 'Nombre',
                  valor: nombre,
                ),

                const SizedBox(height: 18),

                _datoPerfil(
                  icon: Icons.email_outlined,
                  titulo: 'Correo electrónico',
                  valor: correo,
                ),

                const SizedBox(height: 18),

                _datoPerfil(
                  icon: Icons.badge_outlined,
                  titulo: 'Tipo de cuenta',
                  valor: esAdmin ? 'Administrador' : 'Adoptante',
                ),

                const SizedBox(height: 18),

                _datoPerfil(
                  icon: Icons.verified_user_outlined,
                  titulo: 'Estado de sesión',
                  valor: 'Sesión activa',
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Mi actividad',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: HuellitasTheme.moradoOscuro,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Consulta tu actividad dentro de Huellitas.',
            style: TextStyle(
              color: HuellitasTheme.textoSecundario,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),

          _opcion(
            context,
            icon: Icons.assignment_outlined,
            titulo: 'Mis solicitudes',
            descripcion: 'Consulta el estado de tus adopciones',
            destino: const MisSolicitudesScreen(),
          ),

          const SizedBox(height: 12),

          _opcion(
            context,
            icon: Icons.favorite_border,
            titulo: 'Mis favoritos',
            descripcion: 'Revisa las mascotas que guardaste',
            destino: const FavoritosScreen(),
          ),

          if (esAdmin) ...[
            const SizedBox(height: 12),
            _opcion(
              context,
              icon: Icons.admin_panel_settings_outlined,
              titulo: 'Panel de administración',
              descripcion: 'Administra mascotas y solicitudes',
              destino: const AdminScreen(),
            ),
          ],

          const SizedBox(height: 30),

          OutlinedButton.icon(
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
                      onPressed: () {
                        Navigator.pop(dialogContext, false);
                      },
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, true);
                      },
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
              );

              if (confirmar == true && context.mounted) {
                await context
                    .read<SessionProvider>()
                    .cerrarSesion();
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(
                color: Colors.redAccent,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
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
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: HuellitasTheme.rosa.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: HuellitasTheme.morado,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  color: HuellitasTheme.textoSecundario,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                valor,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: HuellitasTheme.moradoOscuro,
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
      color: HuellitasTheme.blanco,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(
          color: HuellitasTheme.borde,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 9,
        ),
        leading: CircleAvatar(
          radius: 23,
          backgroundColor: HuellitasTheme.rosa,
          child: Icon(
            icon,
            color: HuellitasTheme.morado,
          ),
        ),
        title: Text(
          titulo,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: HuellitasTheme.moradoOscuro,
          ),
        ),
        subtitle: Text(
          descripcion,
          style: const TextStyle(
            color: HuellitasTheme.textoSecundario,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: HuellitasTheme.morado,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => destino,
            ),
          );
        },
      ),
    );
  }
}

// Componente de estado del perfil.
class StatusPill extends StatelessWidget {
  final String label;

  const StatusPill({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: HuellitasTheme.rosa.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: HuellitasTheme.moradoOscuro,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
