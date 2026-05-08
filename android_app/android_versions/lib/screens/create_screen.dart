// lib/screens/create_screen.dart

import 'package:flutter/material.dart';
import '../models/t1_post.dart';
import '../services/t1_post_service.dart'; // Asegúrate de renombrar y actualizar tu servicio

class CreateScreen extends StatefulWidget {
  final int userId;
  const CreateScreen({super.key, required this.userId});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl        = TextEditingController();
  final _fechaCtrl         = TextEditingController();
  final _descripcionCtrl   = TextEditingController();
  final _caracteristicasCtrl = TextEditingController();
  final _urlPhotoCtrl      = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final nueva = T1Post(
        nombre:          _nombreCtrl.text.trim(),
        fecha:           _fechaCtrl.text.trim(),
        descripcion:     _descripcionCtrl.text.trim(),
        caracteristicas: _caracteristicasCtrl.text.trim(),
        urlPhoto:        _urlPhotoCtrl.text.trim(),
      );
      // Aquí llamamos al servicio que ahora debe manejar T1Posts
      await T1PostService.create(nueva, widget.userId); 
      
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Post de T1 creado correctamente', style: TextStyle(color: Colors.white)),
            backgroundColor: Color(0xFFE3002B), // Rojo T1
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _fechaCtrl.dispose();
    _descripcionCtrl.dispose();
    _caracteristicasCtrl.dispose();
    _urlPhotoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A), // Fondo oscuro
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E), // Superficie gris oscura
        title: const Text('Nuevo Post de T1',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFE3002B)), // Flecha en rojo
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(_nombreCtrl, 'Título del Post', 'Ej: Victoria en Worlds', Icons.sports_esports),
              _field(_fechaCtrl, 'Fecha', 'Ej: 2 Noviembre 2024', Icons.calendar_today),
              _field(_descripcionCtrl, 'Descripción',
                  'Escribe los detalles de la partida...', Icons.description,
                  maxLines: 3),
              _field(_caracteristicasCtrl, 'Etiquetas/Stats',
                  'MVP Faker, 3-0, KDA perfecto', Icons.analytics),
              _field(_urlPhotoCtrl, 'URL de imagen (opcional)', 'https://...',
                  Icons.image, required: false),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE3002B), // Botón rojo T1
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(
                          color: Colors.white)
                      : const Text('Publicar Post',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, String hint,
      IconData icon,
      {int maxLines = 1, bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: const TextStyle(color: Color(0xFFAAAAAA)), // Gris claro
          hintStyle: const TextStyle(color: Color(0xFF555555)), // Gris oscuro
          prefixIcon: Icon(icon, color: const Color(0xFFE3002B), size: 20), // Icono rojo
          filled: true,
          fillColor: const Color(0xFF1E1E1E),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF333333)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF333333)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFFE3002B), width: 1.5),
          ),
        ),
        validator: required
            ? (v) =>
                (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
            : null,
      ),
    );
  }
}