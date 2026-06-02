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

/// Catálogo de categorías disponibles.
const List<Categoria> categorias = [
  Categoria(nombre: 'Comida', icono: Icons.restaurant, color: Colors.orange),
  Categoria(
      nombre: 'Supermercado',
      icono: Icons.shopping_cart,
      color: Colors.green),
  Categoria(
      nombre: 'Transporte', icono: Icons.directions_car, color: Colors.blue),
  Categoria(
      nombre: 'Entretenimiento', icono: Icons.movie, color: Colors.purple),
  Categoria(
      nombre: 'Salud', icono: Icons.health_and_safety, color: Colors.red),
  Categoria(nombre: 'Otro', icono: Icons.category, color: Colors.grey),
];

/// Devuelve la [Categoria] por su nombre, o la categoría "Otro" como fallback.
Categoria categoriaPorNombre(String nombre) {
  for (final c in categorias) {
    if (c.nombre == nombre) return c;
  }
  return categorias.last; // "Otro"
}
