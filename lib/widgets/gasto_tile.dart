import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/categorias.dart';
import '../models/gasto.dart';
import '../models/perfil.dart';

/// Fila que representa un gasto en una lista (Home / Historial).
class GastoTile extends StatelessWidget {
  final Gasto gasto;
  final List<Perfil> perfiles;
  final VoidCallback? onDelete;

  const GastoTile({
    super.key,
    required this.gasto,
    required this.perfiles,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cat = categoriaPorNombre(gasto.categoria);
    final colorPersona = perfiles.colorDe(gasto.personaId);
    final nombrePersona = perfiles.nombreDe(gasto.personaId);
    final fmtMonto = NumberFormat.currency(locale: 'es_GT', symbol: 'Q ');
    final fmtFecha = DateFormat('d MMM yyyy', 'es');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: Stack(
        alignment: Alignment.bottomRight,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: cat.color.withValues(alpha: 0.18),
            child: Icon(cat.icono, color: cat.color),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: colorPersona,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ],
      ),
      title: Text(
        gasto.categoria,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$nombrePersona • ${fmtFecha.format(gasto.fecha)}'),
          if (gasto.nota.trim().isNotEmpty)
            Text(
              gasto.nota,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            fmtMonto.format(gasto.monto),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  size: 20, color: Colors.black38),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
