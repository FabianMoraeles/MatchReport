import 'package:flutter/material.dart';

/// Muestra un toast oscuro con ícono de check (estilo del diseño).
void mostrarToast(BuildContext context, String mensaje) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF2B2B2B),
      duration: const Duration(milliseconds: 2200),
      elevation: 6,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: const EdgeInsets.only(bottom: 90, left: 40, right: 40),
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF83D5C6), size: 19),
          const SizedBox(width: 9),
          Flexible(
            child: Text(mensaje,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    ),
  );
}
