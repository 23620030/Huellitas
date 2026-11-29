class Mascota {
  final int id;
  final String nombre;
  final String categoria;
  final String raza;
  final int edad;
  final String sexo;
  final String descripcion;
  final String? imagenUrl;
  final String estado;

  const Mascota({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.raza,
    required this.edad,
    required this.sexo,
    required this.descripcion,
    this.imagenUrl,
    required this.estado,
  });

  factory Mascota.fromJson(Map<String, dynamic> json) => Mascota(
        id: int.parse(json['id'].toString()),
        nombre: json['nombre'] ?? '',
        categoria: json['categoria'] ?? '',
        raza: json['raza'] ?? '',
        edad: int.tryParse(json['edad'].toString()) ?? 0,
        sexo: json['sexo'] ?? '',
        descripcion: json['descripcion'] ?? '',
        imagenUrl: json['imagen_url'],
        estado: json['estado'] ?? 'Disponible',
      );
}
