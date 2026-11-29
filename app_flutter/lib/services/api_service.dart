  // Agregar una mascota a favoritos.
  static Future<void> agregarFavorito({
    required String token,
    required String mascotaId,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/favoritos'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'mascota_id': mascotaId,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('No se pudo agregar el favorito');
    }
  }