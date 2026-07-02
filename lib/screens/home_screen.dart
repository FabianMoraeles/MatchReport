import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/gasto.dart';
import '../models/perfil.dart';
import '../services/firestore_service.dart';
import '../services/perfiles_service.dart';
import '../theme/mg_colors.dart';
import '../widgets/gasto_tile.dart';
import '../widgets/resumen_card.dart';
import 'gasto_sheet.dart';

class HomeBody extends StatelessWidget {
  final List<Perfil> perfiles;
  final String activoId;
  final ValueChanged<int> irATab;

  const HomeBody({
    super.key,
    required this.perfiles,
    required this.activoId,
    required this.irATab,
  });

  bool _esEsteMes(DateTime f) {
    final now = DateTime.now();
    return f.year == now.year && f.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    final accent = Theme.of(context).colorScheme.primary;
    final oscuro = PreferenciaTema.oscuro.value;
    final service = FirestoreService();

    String mesLabel() {
      final s = DateFormat('MMMM yyyy', 'es').format(DateTime.now());
      return s[0].toUpperCase() + s.substring(1);
    }

    return StreamBuilder<List<Gasto>>(
      stream: service.gastosStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final gastos = snapshot.data!;
        final delMes = gastos.where((g) => _esEsteMes(g.fecha)).toList();
        double totalDe(String id) => delMes
            .where((g) => g.personaId == id)
            .fold(0.0, (s, g) => s + g.monto);
        final ultimos = gastos.take(6).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
          children: [
            Text('Resumen de ${mesLabel()}',
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: mg.text3)),
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = 0; i < perfiles.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: ResumenCard(
                      nombre: perfiles[i].nombre,
                      color: perfiles[i].color,
                      total: totalDe(perfiles[i].id),
                      oscuro: oscuro,
                      onTap: () => irATab(1),
                    ),
                  ),
                ],
              ],
            ),
            if (perfiles.length < 2)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Esperando a que tu pareja cree su perfil…',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mg.text3, fontSize: 13),
                ),
              ),
            const SizedBox(height: 26),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text('Últimos gastos',
                      style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: mg.text)),
                ),
                if (ultimos.isNotEmpty)
                  GestureDetector(
                    onTap: () => irATab(2),
                    child: Text('Ver todo',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: accent)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (ultimos.isEmpty)
              _vacio(mg)
            else
              Column(
                children: [
                  for (final g in ultimos) ...[
                    GastoTile(
                      gasto: g,
                      perfiles: perfiles,
                      onTap: () => abrirGastoSheet(context,
                          perfiles: perfiles,
                          activoId: activoId,
                          gastoExistente: g),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _vacio(MgColors mg) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.receipt_long, size: 56, color: mg.border),
            const SizedBox(height: 14),
            Text('Aún no hay gastos',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w500, color: mg.text2)),
            const SizedBox(height: 4),
            Text('Toca el + para agregar el primero',
                style: TextStyle(fontSize: 13.5, color: mg.text4)),
          ],
        ),
      );
}
