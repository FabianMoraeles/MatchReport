import 'package:flutter/material.dart';

import '../constants/personas.dart';

/// Perfil de una de las dos personas. Se guarda en Firestore (compartido entre
/// ambos dispositivos) bajo `config/perfiles`, en el campo con su [id] (A | B).
class Perfil {
  final String id; // slotA | slotB
  final String nombre;
  final Color color;

  /// Foto de perfil opcional, codificada en base64 (JPEG reducido).
  /// Se guarda dentro del propio documento de Firestore.
  final String? fotoBase64;

  const Perfil({
    required this.id,
    required this.nombre,
    required this.color,
    this.fotoBase64,
  });

  factory Perfil.fromMap(String id, Map<String, dynamic> map) {
    final rawColor = (map['color'] as num?)?.toInt();
    final foto = map['foto'] as String?;
    return Perfil(
      id: id,
      nombre: (map['nombre'] ?? '') as String,
      color: rawColor != null ? Color(rawColor) : colorDefaultDeSlot(id),
      fotoBase64: (foto != null && foto.isNotEmpty) ? foto : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'nombre': nombre,
        'color': color.toARGB32(),
        'foto': fotoBase64,
      };
}

/// Helpers para trabajar con la lista de perfiles cargada desde Firestore.
extension PerfilesLista on List<Perfil> {
  /// Devuelve el perfil con ese id, o `null` si no existe aún.
  Perfil? porId(String? id) {
    for (final p in this) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Nombre a mostrar para un id; cae a algo legible si el perfil no existe.
  String nombreDe(String? id) => porId(id)?.nombre ?? 'Sin perfil';

  /// Color a mostrar para un id.
  Color colorDe(String? id) => porId(id)?.color ?? colorPerfilDesconocido;
}
