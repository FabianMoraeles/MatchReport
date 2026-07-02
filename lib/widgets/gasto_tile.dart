import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/categorias.dart';
import '../models/gasto.dart';
import '../models/perfil.dart';
import '../theme/mg_colors.dart';

/// Fila que representa un gasto (Home / Historial), estilo del diseño:
/// barra de color de la persona + ícono de categoría + monto.
class GastoTile extends StatelessWidget {
  final Gasto gasto;
  final List<Perfil> perfiles;
  final VoidCallback onTap;

  /// Si es true muestra el punto + nombre de la persona (Historial); si es
  /// false muestra la fecha (Home).
  final bool mostrarPersona;

  const GastoTile({
    super.key,
    required this.gasto,
    required this.perfiles,
    required this.onTap,
    this.mostrarPersona = false,
  });

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    final cat = categoriaPorNombre(gasto.categoria);
    final colorPersona = perfiles.colorDe(gasto.personaId);
    final nombrePersona = perfiles.nombreDe(gasto.personaId);
    final fmtMonto = NumberFormat.currency(locale: 'es_GT', symbol: 'Q ');
    final fmtFecha = DateFormat('d/MM/yyyy', 'es');
    final tieneNota = gasto.nota.trim().isNotEmpty;

    return Material(
      color: mg.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: mg.border),
          ),
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
          child: Row(
            children: [
              // Barra de color de la persona
              Container(width: 4, height: 48, color: colorPersona),
              const SizedBox(width: 10),
              // Ícono de categoría
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(cat.icono, color: cat.color, size: 22),
              ),
              const SizedBox(width: 14),
              // Texto
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cat.nombre,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: mg.text)),
                    if (tieneNota)
                      Text(gasto.nota,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, color: mg.text3)),
                    const SizedBox(height: 1),
                    if (mostrarPersona)
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                                color: colorPersona, shape: BoxShape.circle),
                          ),
                          Text(nombrePersona,
                              style:
                                  TextStyle(fontSize: 11.5, color: mg.text4)),
                        ],
                      )
                    else
                      Text(fmtFecha.format(gasto.fecha),
                          style: TextStyle(fontSize: 11.5, color: mg.text4)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(fmtMonto.format(gasto.monto),
                  style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: mg.text)),
            ],
          ),
        ),
      ),
    );
  }
}
