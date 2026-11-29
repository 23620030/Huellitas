import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/api_config.dart';
import '../providers/session_provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class MisSolicitudesScreen extends StatefulWidget {
  const MisSolicitudesScreen({super.key});
  @override
  State<MisSolicitudesScreen> createState() => _MisSolicitudesScreenState();
}

class _MisSolicitudesScreenState extends State<MisSolicitudesScreen> {
  late Future<List<dynamic>> future;

  Future<List<dynamic>> cargar() async {
    final token = context.read<SessionProvider>().token;
    final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/solicitudes'),
        headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode != 200)
      throw Exception('No se pudieron cargar las solicitudes');
    return jsonDecode(response.body) as List<dynamic>;
  }

  @override
  void initState() {
    super.initState();
    future = Future.value([]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => future = cargar());
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mis solicitudes')),
        body: FutureBuilder<List<dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError)
              return Center(child: Text(snapshot.error.toString()));
            final items = snapshot.data ?? [];
            if (items.isEmpty)
              return const Center(
                  child: Text('Aún no has enviado solicitudes.'));
            return ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final item = items[i];
                return ListTile(
                  leading: const Icon(Icons.pets),
                  title: Text(item['mascota'] ?? 'Mascota'),
                  subtitle: Text('Estado: ${item['estado']}'),
                );
              },
            );
          },
        ),
      );
}
