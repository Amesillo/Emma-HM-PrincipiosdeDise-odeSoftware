// lib/models/t1_post.dart

class T1Post {
  final int? id;
  final String nombre;
  final String fecha;
  final String descripcion;
  final String caracteristicas;
  final String urlPhoto;

  T1Post({
    this.id,
    required this.nombre,
    required this.fecha,
    required this.descripcion,
    required this.caracteristicas,
    required this.urlPhoto,
  });

  /// Convert JSON to T1Post object
  factory T1Post.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int?;
    return T1Post(
      id:              (id == null || id <= 0) ? null : id,
      nombre:          json['nombre']          ?? '',
      fecha:           json['fecha']           ?? '',
      descripcion:     json['descripcion']     ?? '',
      caracteristicas: json['caracteristicas'] ?? '',
      urlPhoto:        json['urlPhoto']        ?? '',
    );
  }

  /// Convert T1Post object to JSON
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'nombre':          nombre,
      'fecha':           fecha,
      'descripcion':     descripcion,
      'caracteristicas': caracteristicas,
      'urlPhoto':        urlPhoto,
    };
    // Solo incluir el id si no es null y es válido
    if (id != null && id! > 0) {
      data['id'] = id!;
    }
    return data;
  }

  /// Lista de características separadas por coma
  List<String> get caracteristicasList =>
      caracteristicas.split(',').map((e) => e.trim()).toList();

  @override
  String toString() =>
      'T1Post(id: $id, nombre: $nombre, fecha: $fecha)';
}