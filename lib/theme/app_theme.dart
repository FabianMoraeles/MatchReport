import 'package:flutter/material.dart';

import 'mg_colors.dart';
import 'temas.dart';

/// Color de acento por defecto cuando aún no hay perfil activo.
const Color accentPorDefecto = Color(0xFF2E7D32);

/// Construye el ThemeData combinando:
/// - el tema visual elegido ([tema]: paleta + tipografía),
/// - el color personal del usuario activo ([accentUsuario]),
/// - y el modo oscuro.
///
/// Si el tema define [TemaApp.acentoFijo], ese acento manda sobre el color
/// del usuario (solo para la interfaz; la identidad por persona se mantiene).
ThemeData construirTema(TemaApp tema, Color accentUsuario, bool oscuro) {
  final brillo = oscuro ? Brightness.dark : Brightness.light;
  final MgColors mg = oscuro ? tema.oscuro : tema.claro;
  final accent = tema.acentoFijo ?? accentUsuario;

  final base = ThemeData(
    useMaterial3: true,
    brightness: brillo,
    colorScheme: ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brillo,
    ).copyWith(primary: accent),
    scaffoldBackgroundColor: mg.bg,
    extensions: [mg],
  );

  return base.copyWith(
    textTheme: tema
        .fuente(base.textTheme)
        .apply(bodyColor: mg.text, displayColor: mg.text),
    cardTheme: CardThemeData(
      color: mg.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
