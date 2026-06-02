import 'package:flutter/material.dart';

import '../constants/personas.dart';

/// Fila de círculos de color seleccionables (paleta de [coloresPerfil]).
class ColorPicker extends StatelessWidget {
  final Color seleccionado;
  final ValueChanged<Color> onChanged;

  const ColorPicker({
    super.key,
    required this.seleccionado,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final color in coloresPerfil)
          GestureDetector(
            onTap: () => onChanged(color),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.toARGB32() == seleccionado.toARGB32()
                      ? Colors.black87
                      : Colors.transparent,
                  width: 3,
                ),
              ),
              child: color.toARGB32() == seleccionado.toARGB32()
                  ? const Icon(Icons.check, color: Colors.white, size: 22)
                  : null,
            ),
          ),
      ],
    );
  }
}
