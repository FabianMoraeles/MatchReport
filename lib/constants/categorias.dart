import 'package:flutter/material.dart';

/// Categoría de un gasto, con su ícono y color asociados.
class Categoria {
  final String nombre;
  final IconData icono;
  final Color color;

  const Categoria({
    required this.nombre,
    required this.icono,
    required this.color,
  });
}

/// Catálogo de categorías disponibles (orden e íconos del diseño).
const List<Categoria> categorias = [
  Categoria(nombre: 'Comida', icono: Icons.restaurant, color: Color(0xFFFF9800)),
  Categoria(
      nombre: 'Transporte',
      icono: Icons.directions_car,
      color: Color(0xFF2196F3)),
  Categoria(
      nombre: 'Supermercado',
      icono: Icons.shopping_cart,
      color: Color(0xFF4CAF50)),
  Categoria(
      nombre: 'Entretenimiento',
      icono: Icons.local_movies,
      color: Color(0xFF9C27B0)),
  Categoria(
      nombre: 'Salud',
      icono: Icons.health_and_safety,
      color: Color(0xFFF44336)),
  Categoria(nombre: 'Otro', icono: Icons.more_horiz, color: Color(0xFF757575)),
];

/// Devuelve la [Categoria] por su nombre, o la categoría "Otro" como fallback.
Categoria categoriaPorNombre(String nombre) {
  for (final c in categorias) {
    if (c.nombre == nombre) return c;
  }
  return categorias.last; // "Otro"
}
