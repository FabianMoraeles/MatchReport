import 'package:flutter/material.dart';

/// Identificadores estables de los dos perfiles (slots).
///
/// Los gastos se guardan por estos IDs, no por nombre, para que renombrar
/// un perfil no rompa el historial ni los totales.
const String slotA = 'A';
const String slotB = 'B';

/// Los dos slots disponibles, en orden.
const List<String> slots = [slotA, slotB];

/// Paleta de colores que el usuario puede elegir para su perfil.
const List<Color> coloresPerfil = [
  Color(0xFF4FC3F7), // azul claro
  Color(0xFFF48FB1), // rosa claro
  Color(0xFF81C784), // verde
  Color(0xFFFFB74D), // ámbar
  Color(0xFFBA68C8), // morado
  Color(0xFF4DB6AC), // teal
];

/// Color por defecto sugerido para cada slot.
Color colorDefaultDeSlot(String slot) =>
    slot == slotA ? coloresPerfil[0] : coloresPerfil[1];

/// Color de respaldo cuando un perfil no existe todavía.
const Color colorPerfilDesconocido = Color(0xFF90A4AE);
