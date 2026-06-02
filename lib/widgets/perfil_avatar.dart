import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Avatar de un perfil: muestra la foto (base64) si existe, o un círculo con
/// la inicial del nombre sobre el color del perfil.
class PerfilAvatar extends StatelessWidget {
  final String nombre;
  final Color color;
  final String? fotoBase64;
  final double radius;

  const PerfilAvatar({
    super.key,
    required this.nombre,
    required this.color,
    this.fotoBase64,
    this.radius = 22,
  });

  Uint8List? get _bytes {
    final foto = fotoBase64;
    if (foto == null || foto.isEmpty) return null;
    try {
      return base64Decode(foto);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: color,
        backgroundImage: MemoryImage(bytes),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(
        nombre.isNotEmpty ? nombre[0].toUpperCase() : '?',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }
}
