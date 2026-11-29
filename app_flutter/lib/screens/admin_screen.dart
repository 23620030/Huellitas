import 'package:flutter/material.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Administración')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Card(
                child: ListTile(
                    leading: Icon(Icons.pets),
                    title: Text('Administrar mascotas'),
                    subtitle: Text(
                        'El CRUD de mascotas está disponible mediante la API.'))),
            Card(
                child: ListTile(
                    leading: Icon(Icons.assignment),
                    title: Text('Administrar solicitudes'),
                    subtitle: Text(
                        'La API permite consultar y cambiar estados de solicitudes.'))),
            Card(
                child: ListTile(
                    leading: Icon(Icons.people),
                    title: Text('Usuarios'),
                    subtitle:
                        Text('Gestión de usuarios pendiente de interfaz.'))),
          ],
        ),
      );
}
