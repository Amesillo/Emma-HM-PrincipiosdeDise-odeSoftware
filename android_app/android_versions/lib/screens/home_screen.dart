import 'package:flutter/material.dart';
import '../models/t1_post.dart'; // Actualizado al nuevo modelo
import '../models/user.dart';
import '../services/t1_post_service.dart'; // Actualizado al nuevo servicio
import 'detail_screen.dart';
import 'create_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final User currentUser;
  const HomeScreen({super.key, required this.currentUser});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<T1Post>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _future = T1PostService.getAll(widget.currentUser.id);
    });
  }

  Future<void> _delete(int id) async {
    await T1PostService.delete(id);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A), // Fondo negro T1
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E), // Superficie gris oscuro
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFE3002B).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.sports_esports, // Icono gamer
                color: Color(0xFFE3002B), // Rojo T1
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'T1 Esports Feed',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    widget.currentUser.nombre,
                    style: const TextStyle(
                      color: Color(0xFFAAAAAA),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFAAAAAA)),
            onPressed: _load,
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Color(0xFFE3002B)),
            onPressed: () async {
              final updated = await Navigator.push<User>(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(user: widget.currentUser),
                ),
              );
              if (updated != null) _load();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE3002B), // Rojo T1
        foregroundColor: Colors.white,
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CreateScreen(userId: widget.currentUser.id),
            ),
          );
          if (created == true) _load();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<T1Post>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFE3002B)),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.redAccent,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${snapshot.error}',
                    style: const TextStyle(color: Color(0xFFAAAAAA)),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh, color: Color(0xFFE3002B)),
                    label: const Text(
                      'Reintentar',
                      style: TextStyle(color: Color(0xFFE3002B)),
                    ),
                  ),
                ],
              ),
            );
          }

          final posts = snapshot.data ?? [];
          if (posts.isEmpty) {
            return const Center(
              child: Text(
                'No hay posts aún. ¡Crea el primero!',
                style: TextStyle(color: Color(0xFFAAAAAA)),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: posts.length,
            itemBuilder: (context, i) =>
                _PostCard(post: posts[i], onDelete: _delete),
          );
        },
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final T1Post post;
  final Future<void> Function(int) onDelete;
  const _PostCard({required this.post, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(post: post)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E), // Superficie T1
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF333333)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: post.urlPhoto.isNotEmpty
                  ? Image.network(
                      post.urlPhoto,
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          post.nombre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3002B).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE3002B).withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          'ID ${post.id}',
                          style: const TextStyle(
                            color: Color(0xFFE3002B),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    post.fecha,
                    style: const TextStyle(
                      color: Color(0xFFAAAAAA),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    post.descripcion,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFCCCCCC),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: post.caracteristicasList
                        .take(3)
                        .map(
                          (c) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A2A2A),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFF444444),
                              ),
                            ),
                            child: Text(
                              c,
                              style: const TextStyle(
                                color: Color(0xFFCCCCCC),
                                fontSize: 11,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFAAAAAA),
                        size: 20,
                      ),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: const Color(0xFF1E1E1E),
                            title: const Text(
                              'Eliminar',
                              style: TextStyle(color: Colors.white),
                            ),
                            content: Text(
                              '¿Eliminar post "${post.nombre}"?',
                              style: const TextStyle(color: Color(0xFFAAAAAA)),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text(
                                  'Cancelar',
                                  style: TextStyle(color: Color(0xFFAAAAAA)),
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'Eliminar',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (ok == true && post.id != null) {
                          await onDelete(post.id!);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    height: 140,
    width: double.infinity,
    color: const Color(0xFF111111),
    child: const Center(
      child: Icon(Icons.sports_esports, color: Color(0xFFE3002B), size: 50),
    ),
  );
}