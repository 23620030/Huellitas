import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/session_provider.dart';
import 'mis_solicitudes_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
        const SizedBox(height: 12),
        Center(
            child: Text(session.nombre ?? 'Usuario',
                style: Theme.of(context).textTheme.titleLarge)),
        Center(child: Text(session.rol ?? 'adoptante')),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.assignment_outlined),
          title: const Text('Mis solicitudes'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const MisSolicitudesScreen())),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Cerrar sesión'),
          onTap: () => session.cerrarSesion(),
        ),
      ],
    );
  }
}
