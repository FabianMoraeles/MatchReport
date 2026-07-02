import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/gasto.dart';
import '../models/perfil.dart';
import '../services/firestore_service.dart';
import '../theme/mg_colors.dart';
import '../widgets/gasto_tile.dart';
import 'gasto_sheet.dart';

class HistorialBody extends StatefulWidget {
  final List<Perfil> perfiles;
  final String activoId;

  const HistorialBody(
      {super.key, required this.perfiles, required this.activoId});

  @override
  State<HistorialBody> createState() => _HistorialBodyState();
}

class _HistorialBodyState extends State<HistorialBody> {
  final _service = FirestoreService();

  /// `null` = todos; de lo contrario id de perfil.
  String? _filtro;

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    final fmtDia = DateFormat("d 'de' MMMM", 'es');

    return StreamBuilder<List<Gasto>>(
      stream: _service.gastosStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        var gastos = snapshot.data!;
        if (_filtro != null) {
          gastos = gastos.where((g) => g.personaId == _filtro).toList();
        }

        // Agrupar por fecha (yyyy-MM-dd), ya vienen ordenados desc.
        final grupos = <String, List<Gasto>>{};
        final orden = <String>[];
        for (final g in gastos) {
          final key = DateFormat('yyyy-MM-dd').format(g.fecha);
          if (!grupos.containsKey(key)) {
            grupos[key] = [];
            orden.add(key);
          }
          grupos[key]!.add(g);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          children: [
            Row(
              children: [
                _filtroChip('Todos', null, Theme.of(context).colorScheme.primary, mg),
                for (final p in widget.perfiles) ...[
                  const SizedBox(width: 8),
                  _filtroChip(p.nombre, p.id, p.color, mg),
                ],
              ],
            ),
            const SizedBox(height: 18),
            if (orden.isEmpty)
              _vacio(mg)
            else
              for (final key in orden) ...[
                Row(
                  children: [
                    Icon(Icons.event, size: 17, color: mg.text4),
                    const SizedBox(width: 8),
                    Text(fmtDia.format(grupos[key]!.first.fecha),
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: mg.text3)),
                    const SizedBox(width: 8),
                    Expanded(child: Container(height: 1, color: mg.border)),
                  ],
                ),
                const SizedBox(height: 10),
                for (final g in grupos[key]!) ...[
                  GastoTile(
                    gasto: g,
                    perfiles: widget.perfiles,
                    mostrarPersona: true,
                    onTap: () => abrirGastoSheet(context,
                        perfiles: widget.perfiles,
                        activoId: widget.activoId,
                        gastoExistente: g),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }

  Widget _vacio(MgColors mg) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.filter_alt_off, size: 52, color: mg.border),
            const SizedBox(height: 12),
            Text('No se encontraron gastos',
                style: TextStyle(fontSize: 15, color: mg.text2)),
            const SizedBox(height: 4),
            Text('Prueba con otro filtro',
                style: TextStyle(fontSize: 13, color: mg.text4)),
          ],
        ),
      );

  Widget _filtroChip(String label, String? id, Color color, MgColors mg) {
    final sel = _filtro == id;
    return GestureDetector(
      onTap: () => setState(() => _filtro = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? color : mg.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: sel ? color : mg.border),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: sel ? Colors.white : mg.text2)),
      ),
    );
  }
}
