import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'mg_colors.dart';

/// Color de acento por defecto cuando aún no hay perfil activo.
const Color accentPorDefecto = Color(0xFF2E7D32);

/// Construye el tema de la app a partir del color de acento del usuario activo
/// y de si está en modo oscuro. El acento tiñe botones, chips, FAB y resaltados.
ThemeData construirTema(Color accent, bool oscuro) {
  final brillo = oscuro ? Brightness.dark : Brightness.light;
  final mg = oscuro ? MgColors.dark : MgColors.light;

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
    textTheme: GoogleFonts.robotoTextTheme(base.textTheme)
        .apply(bodyColor: mg.text, displayColor: mg.text),
    cardTheme: CardThemeData(
      color: mg.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
