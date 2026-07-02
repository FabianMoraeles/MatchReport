import 'package:flutter/material.dart';

/// Identificadores estables de los dos perfiles (slots).
///
/// Los gastos se guardan por estos IDs, no por nombre, para que renombrar
/// un perfil no rompa el historial ni los totales.
const String slotA = 'A';
const String slotB = 'B';

/// Los dos slots disponibles, en orden.
const List<String> slots = [slotA, slotB];

/// Paleta de colores que el usuario puede elegir para su perfil (diseño).
const List<Color> coloresPerfil = [
  Color(0xFF2E7D32), // verde
  Color(0xFF00897B), // teal
  Color(0xFF1565C0), // azul
  Color(0xFF3949AB), // índigo
  Color(0xFF6A1B9A), // morado
  Color(0xFFC2185B), // rosa fuerte
  Color(0xFFD32F2F), // rojo
  Color(0xFFE65100), // naranja
];

/// Color por defecto sugerido para cada slot.
Color colorDefaultDeSlot(String slot) =>
    slot == slotA ? const Color(0xFF2E7D32) : const Color(0xFFD32F2F);

/// Color de respaldo cuando un perfil no existe todavía.
const Color colorPerfilDesconocido = Color(0xFF90A4AE);
