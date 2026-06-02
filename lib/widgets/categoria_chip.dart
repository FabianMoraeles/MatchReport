import 'package:flutter/material.dart';

import '../constants/categorias.dart';

/// Chip seleccionable de categoría: ícono + nombre.
class CategoriaChip extends StatelessWidget {
  final Categoria categoria;
  final bool seleccionada;
  final VoidCallback onTap;

  const CategoriaChip({
    super.key,
    required this.categoria,
    required this.seleccionada,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = categoria.color;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: seleccionada ? color.withValues(alpha: 0.18) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: seleccionada ? color : Colors.grey.shade300,
            width: seleccionada ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(categoria.icono, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              categoria.nombre,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: seleccionada ? FontWeight.bold : FontWeight.normal,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
