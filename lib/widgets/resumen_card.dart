import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'perfil_avatar.dart';

/// Card que muestra el total gastado por una persona.
class ResumenCard extends StatelessWidget {
  final String nombre;
  final Color color;
  final double total;
  final String? fotoBase64;

  const ResumenCard({
    super.key,
    required this.nombre,
    required this.color,
    required this.total,
    this.fotoBase64,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'es_GT', symbol: 'Q ');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PerfilAvatar(
                nombre: nombre,
                color: color,
                fotoBase64: fotoBase64,
                radius: 14,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  nombre,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            fmt.format(total),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'este mes',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
