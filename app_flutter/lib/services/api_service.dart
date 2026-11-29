
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/mascota.dart';

class ApiService {
  static Future<List<Mascota>> obtenerMascotas({
    String? buscar,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/mascotas',
    ).replace(
      queryParameters:
          buscar == null || buscar.isEmpty
              ? null
              : {'buscar': buscar},
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('No se pudieron cargar las mascotas');
    }

    final List data = jsonDecode(response.body);
    return data.map((e) => Mascota.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> login(
    String correo,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'correo': correo,
        'password': password,
      }),
    );

    final data =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200) {
      throw Exception(
        data['mensaje'] ?? 'No fue posible iniciar sesión',
      );
    }

    return data;
  }

  static Future<void> registrar({
    required String nombre,
    required String correo,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/registro'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'nombre': nombre,
        'correo': correo,
        'password': password,
      }),
    );

    final data =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 201) {
      throw Exception(
        data['mensaje'] ?? 'No fue posible registrarse',
      );
    }
  }

  // Registrar una solicitud de adopción.
  static Future<void> crearSolicitud({
    required String token,
    required int mascotaId,
    required String motivo,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/solicitudes'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'mascota_id': mascotaId,
        'motivo': motivo,
      }),
    );

    final data =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 201) {
      throw Exception(
        data['mensaje'] ?? 'No fue posible enviar la solicitud',
      );
    }
  }

  // Obtener la lista de favoritos.
  static Future<List<dynamic>> obtenerFavoritos({
    required String token,
  }) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/favoritos'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('No se pudieron cargar los favoritos');
    }

    return jsonDecode(response.body) as List<dynamic>;
  }

  // Eliminar una mascota de favoritos.
  static Future<void> eliminarFavorito({
    required String token,
    required String mascotaId,
  }) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/favoritos/$mascotaId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('No se pudo eliminar el favorito');
    }
  }
}
