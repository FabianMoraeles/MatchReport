import 'package:flutter/material.dart';

import '../models/gasto.dart';
import '../models/perfil.dart';
import '../services/firestore_service.dart';
import '../widgets/gasto_tile.dart';
import '../widgets/resumen_card.dart';
import 'perfil_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<Perfil> perfiles;
  final String miPerfilId;

  const HomeScreen({
    super.key,
    required this.perfiles,
    required this.miPerfilId,
  });

  /// ¿El gasto ocurrió en el mes/año actual?
  bool _esEsteMes(DateTime f) {
    final now = DateTime.now();
    return f.year == now.year && f.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos Pareja',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Mi perfil',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PerfilScreen(miPerfilId: miPerfilId),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Gasto>>(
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
              .fold(0.0, (sum, g) => sum + g.monto);

          final ultimos = gastos.take(5).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  for (var i = 0; i < perfiles.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: ResumenCard(
                        nombre: perfiles[i].nombre,
                        color: perfiles[i].color,
                        total: totalDe(perfiles[i].id),
                        fotoBase64: perfiles[i].fotoBase64,
                      ),
                    ),
                  ],
                ],
              ),
              if (perfiles.length < 2)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Esperando a que tu pareja cree su perfil en su teléfono…',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ),
              const SizedBox(height: 24),
              const Text('Últimos gastos',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (ultimos.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                        'Aún no hay gastos registrados.\n¡Agrega el primero con el botón +!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54)),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final g in ultimos)
                        GastoTile(gasto: g, perfiles: perfiles),
                    ],
                  ),
                ),
              const SizedBox(height: 80), // espacio para el FAB
            ],
          );
        },
      ),
    );
  }
}
