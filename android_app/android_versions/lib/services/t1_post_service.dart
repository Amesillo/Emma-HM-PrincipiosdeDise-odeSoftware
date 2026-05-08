// lib/services/t1_post_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/t1_post.dart';

class T1PostService {
  static const String _base = 'https://t1-backend-6pig.onrender.com'; 
  static const String baseUrl = '$_base/api/t1-posts';

  static Future<List<T1Post>> getAll(int userId) async {
    final response = await http.get(Uri.parse('$baseUrl?userId=$userId'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((item) => T1Post.fromJson(item)).toList();
    } else {
      throw Exception('Error al conectar con el servidor');
    }
  }

  static Future<T1Post> create(T1Post post, int userId) async {
    // CORRECCIÓN: Quitamos el ID fijo y usamos el que viene de la sesión real
    final response = await http.post(
      Uri.parse('$baseUrl?userId=$userId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nombre': post.nombre,
        'fecha': post.fecha,
        'descripcion': post.descripcion,
        'caracteristicas': post.caracteristicas,
        'urlPhoto': post.urlPhoto,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return T1Post.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al crear el post: ${response.body}');
    }
  }
  
  // ... (el resto de funciones de borrar, comentarios y reacciones se quedan igual)
  static Future<void> delete(int id) async => await http.delete(Uri.parse('$baseUrl/$id'));

  static Future<List<Map<String, dynamic>>> getComentarios(int postId) async {
    final response = await http.get(Uri.parse('$baseUrl/$postId/comentarios'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Error al obtener comentarios');
    }
  }

  static Future<void> agregarComentario(int postId, String texto) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$postId/comentarios'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'texto': texto}),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al agregar comentario: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> getConteoReacciones(int postId) async {
    final response = await http.get(Uri.parse('$baseUrl/$postId/reacciones/conteo'));
    if (response.statusCode == 200) return Map<String, dynamic>.from(jsonDecode(response.body));
    return {};
  }

  static Future<void> agregarReaccion(int postId, String tipo) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$postId/reacciones'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'tipo': tipo}),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al agregar reacción: ${response.statusCode}');
    }
  }
}