import 'package:flutter/material.dart';

import '../models/gasto.dart';
import '../models/perfil.dart';
import '../services/firestore_service.dart';
import '../widgets/gasto_tile.dart';

class HistorialScreen extends StatefulWidget {
  final List<Perfil> perfiles;

  const HistorialScreen({super.key, required this.perfiles});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final _service = FirestoreService();

  /// `null` = todos; de lo contrario filtra por id de perfil.
  String? _filtroPerfilId;

  Future<void> _confirmarEliminar(Gasto gasto) async {
    final nombre = widget.perfiles.nombreDe(gasto.personaId);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar gasto'),
        content:
            Text('¿Eliminar el gasto de ${gasto.categoria} ($nombre)?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok == true && gasto.id != null) {
      await _service.eliminarGasto(gasto.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gasto eliminado')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: _filtroPerfilId == null,
                  onSelected: (_) => setState(() => _filtroPerfilId = null),
                ),
                for (final p in widget.perfiles) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(p.nombre),
                    selected: _filtroPerfilId == p.id,
                    selectedColor: p.color.withValues(alpha: 0.4),
                    onSelected: (_) =>
                        setState(() => _filtroPerfilId = p.id),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Gasto>>(
              stream: _service.gastosStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var gastos = snapshot.data!;
                if (_filtroPerfilId != null) {
                  gastos = gastos
                      .where((g) => g.personaId == _filtroPerfilId)
                      .toList();
                }
                if (gastos.isEmpty) {
                  return const Center(
                    child: Text('No hay gastos.',
                        style: TextStyle(color: Colors.black54)),
                  );
                }
                return RefreshIndicator(
                  // El stream ya es en tiempo real; el pull-to-refresh
                  // sólo da feedback visual.
                  onRefresh: () async => await Future<void>.delayed(
                      const Duration(milliseconds: 400)),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 80),
                    itemCount: gastos.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 64),
                    itemBuilder: (context, i) => GastoTile(
                      gasto: gastos[i],
                      perfiles: widget.perfiles,
                      onDelete: () => _confirmarEliminar(gastos[i]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
