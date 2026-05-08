// lib/screens/detail_screen.dart

import 'package:flutter/material.dart';
import '../models/t1_post.dart';
import '../services/t1_post_service.dart'; // Recuerda renombrar tu servicio

class DetailScreen extends StatefulWidget {
  final T1Post post; // Cambiado de AndroidVersion a T1Post
  const DetailScreen({super.key, required this.post});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final TextEditingController _comentarioCtrl = TextEditingController();
  List<Map<String, dynamic>> _comentarios = [];
  Map<String, dynamic> _reacciones = {};
  bool _loadingComentarios = true;
  bool _loadingReacciones = true;

  final List<Map<String, String>> _tiposReaccion = [
    {'tipo': 'like', 'emoji': '👍'},
    {'tipo': 'love', 'emoji': '❤️'},
    {'tipo': 'fire', 'emoji': '🔥'}, // Un poco más de estilo competitivo
    {'tipo': 'wow', 'emoji': '😮'},
    {'tipo': 'crown', 'emoji': '👑'}, // ¡La corona del Rey Demonio!
  ];

  @override
  void initState() {
    super.initState();
    if (widget.post.id != null) {
      _cargarDatos();
    }
  }

  Future<void> _cargarDatos() async {
    await Future.wait([_cargarComentarios(), _cargarReacciones()]);
  }

  Future<void> _cargarComentarios() async {
    try {
      final data = await T1PostService.getComentarios(widget.post.id!);
      if (mounted) {
        setState(() {
          _comentarios = data;
          _loadingComentarios = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingComentarios = false;
        });
      }
    }
  }

  Future<void> _cargarReacciones() async {
    try {
      final data = await T1PostService.getConteoReacciones(widget.post.id!);
      if (mounted) {
        setState(() {
          _reacciones = data;
          _loadingReacciones = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingReacciones = false;
        });
      }
    }
  }

  Future<void> _enviarComentario() async {
    final texto = _comentarioCtrl.text.trim();
    if (texto.isEmpty || widget.post.id == null) return;
    try {
      await T1PostService.agregarComentario(widget.post.id!, texto);
      _comentarioCtrl.clear();
      await _cargarComentarios();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _reaccionar(String tipo) async {
    if (widget.post.id == null) return;
    try {
      await T1PostService.agregarReaccion(widget.post.id!, tipo);
      await _cargarReacciones();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A), // Fondo T1
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF1E1E1E), // Superficie T1
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFE3002B)), // Rojo T1
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: widget.post.urlPhoto.isNotEmpty
                  ? Image.network(
                      widget.post.urlPhoto,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _gradientPlaceholder(),
                    )
                  : _gradientPlaceholder(),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Nombre + badge ID ──────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.post.nombre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3002B).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE3002B).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'ID ${widget.post.id ?? "-"}',
                          style: const TextStyle(
                            color: Color(0xFFE3002B), // Rojo T1
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // ── Fecha ──────────────────────────────────────
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: Color(0xFFAAAAAA),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.post.fecha,
                        style: const TextStyle(
                          color: Color(0xFFAAAAAA),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Descripción ────────────────────────────────
                  _sectionTitle('Descripción'),
                  const SizedBox(height: 8),
                  Text(
                    widget.post.descripcion,
                    style: const TextStyle(
                      color: Color(0xFFCCCCCC),
                      fontSize: 14,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Características ────────────────────────────
                  _sectionTitle('Etiquetas / Stats'),
                  const SizedBox(height: 12),
                  ...widget.post.caracteristicasList.map(
                    (c) => _featureItem(c),
                  ),
                  const SizedBox(height: 24),

                  // ── Reacciones ─────────────────────────────────
                  _sectionTitle('Reacciones'),
                  const SizedBox(height: 12),
                  _loadingReacciones
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE3002B),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: _tiposReaccion.map((r) {
                            final count = _reacciones[r['tipo']] ?? 0;
                            return GestureDetector(
                              onTap: () => _reaccionar(r['tipo']!),
                              child: Column(
                                children: [
                                  Text(
                                    r['emoji']!,
                                    style: const TextStyle(fontSize: 28),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$count',
                                    style: const TextStyle(
                                      color: Color(0xFFE3002B),
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                  const SizedBox(height: 24),

                  // ── Comentarios ────────────────────────────────
                  _sectionTitle('Comentarios'),
                  const SizedBox(height: 12),

                  // Input
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E), // T1 Superficie
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF333333),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _comentarioCtrl,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Escribe un comentario...',
                              hintStyle: TextStyle(color: Color(0xFFAAAAAA)),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.send,
                            color: Color(0xFFE3002B), // Rojo T1
                          ),
                          onPressed: _enviarComentario,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Lista comentarios
                  _loadingComentarios
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFE3002B),
                          ),
                        )
                      : _comentarios.isEmpty
                      ? const Center(
                          child: Text(
                            'No hay comentarios aún. ¡Sé el primero!',
                            style: TextStyle(
                              color: Color(0xFFAAAAAA),
                              fontSize: 13,
                            ),
                          ),
                        )
                      : Column(
                          children: _comentarios
                              .map((c) => _comentarioItem(c))
                              .toList(),
                        ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _comentarioItem(Map<String, dynamic> comentario) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF333333),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.chat_bubble_outline, color: Color(0xFFE3002B), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              comentario['texto'] ?? '',
              style: const TextStyle(
                color: Color(0xFFCCCCCC),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradientPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1E1E), Color(0xFF0A0A0A)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.sports_esports, size: 80, color: Color(0xFFE3002B)), // Ícono de mando de juegos
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _featureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.arrow_right, color: Color(0xFFE3002B), size: 18),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFFCCCCCC),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}