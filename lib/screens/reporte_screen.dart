import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/categorias.dart';
import '../models/gasto.dart';
import '../models/perfil.dart';
import '../services/firestore_service.dart';

enum _RangoTipo { semana, mes, personalizado }

class ReporteScreen extends StatefulWidget {
  final List<Perfil> perfiles;

  const ReporteScreen({super.key, required this.perfiles});

  @override
  State<ReporteScreen> createState() => _ReporteScreenState();
}

class _ReporteScreenState extends State<ReporteScreen> {
  final _service = FirestoreService();
  final _fmtMonto = NumberFormat.currency(locale: 'es_GT', symbol: 'Q ');

  _RangoTipo _tipo = _RangoTipo.mes;
  late DateTime _desde;
  late DateTime _hasta;

  Future<List<Gasto>>? _future;

  @override
  void initState() {
    super.initState();
    _aplicarRango(_RangoTipo.mes);
  }

  /// Fecha máxima seleccionable: hoy (fin del día).
  DateTime get _maxFecha {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  void _aplicarRango(_RangoTipo tipo) {
    final now = DateTime.now();
    switch (tipo) {
      case _RangoTipo.semana:
        final inicioSemana = now.subtract(Duration(days: now.weekday - 1));
        _desde =
            DateTime(inicioSemana.year, inicioSemana.month, inicioSemana.day);
        _hasta = _maxFecha;
        break;
      case _RangoTipo.mes:
        _desde = DateTime(now.year, now.month, 1);
        final finMes = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        _hasta = finMes.isAfter(_maxFecha) ? _maxFecha : finMes;
        break;
      case _RangoTipo.personalizado:
        // Conserva el rango actual pero válido: "hasta" no puede ser futuro
        // ni anterior a "desde".
        if (_hasta.isAfter(_maxFecha)) _hasta = _maxFecha;
        if (_desde.isAfter(_hasta)) {
          _desde = DateTime(_hasta.year, _hasta.month, _hasta.day);
        }
        break;
    }
    setState(() {
      _tipo = tipo;
      _future = _service.gastosPorRango(_desde, _hasta);
    });
  }

  Future<void> _elegirDesde() async {
    final inicial = _desde.isAfter(_hasta) ? _hasta : _desde;
    final picked = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2020),
      lastDate: _hasta, // no puede ser posterior a "hasta"
      locale: const Locale('es'),
      helpText: 'Fecha de inicio',
    );
    if (picked != null) {
      setState(() {
        _desde = DateTime(picked.year, picked.month, picked.day);
        _tipo = _RangoTipo.personalizado;
        _future = _service.gastosPorRango(_desde, _hasta);
      });
    }
  }

  Future<void> _elegirHasta() async {
    var inicial = _hasta;
    if (inicial.isAfter(_maxFecha)) inicial = _maxFecha;
    if (inicial.isBefore(_desde)) inicial = _desde;
    final picked = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: _desde, // no puede ser anterior a "desde"
      lastDate: _maxFecha,
      locale: const Locale('es'),
      helpText: 'Fecha de fin',
    );
    if (picked != null) {
      setState(() {
        _hasta = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
        _tipo = _RangoTipo.personalizado;
        _future = _service.gastosPorRango(_desde, _hasta);
      });
    }
  }

  Widget _pickerBtn(String label, DateTime fecha, VoidCallback onTap) {
    final fmt = DateFormat('d MMM yyyy', 'es');
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        alignment: Alignment.centerLeft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.black54)),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14),
              const SizedBox(width: 6),
              Flexible(
                child: Text(fmt.format(fecha),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmtFecha = DateFormat('d MMM', 'es');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reporte',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SegmentedButton<_RangoTipo>(
                  segments: const [
                    ButtonSegment(
                        value: _RangoTipo.semana, label: Text('Semana')),
                    ButtonSegment(value: _RangoTipo.mes, label: Text('Mes')),
                    ButtonSegment(
                        value: _RangoTipo.personalizado,
                        label: Text('Personalizado')),
                  ],
                  selected: {_tipo},
                  onSelectionChanged: (sel) => _aplicarRango(sel.first),
                ),
                const SizedBox(height: 8),
                Text('${fmtFecha.format(_desde)} – ${fmtFecha.format(_hasta)}',
                    style: const TextStyle(color: Colors.black54)),
                if (_tipo == _RangoTipo.personalizado) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: _pickerBtn('Desde', _desde, _elegirDesde)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _pickerBtn('Hasta', _hasta, _elegirHasta)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Gasto>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _tabla(snapshot.data!);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabla(List<Gasto> gastos) {
    if (widget.perfiles.length < 2) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'La comparación aparece cuando ambas personas tienen perfil.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    final p1 = widget.perfiles[0];
    final p2 = widget.perfiles[1];

    double monto(String id, [String? categoria]) => gastos
        .where((g) =>
            g.personaId == id &&
            (categoria == null || g.categoria == categoria))
        .fold(0.0, (s, g) => s + g.monto);

    final total1 = monto(p1.id);
    final total2 = monto(p2.id);
    final diff = (total1 - total2).abs();
    final quienMas = total1 >= total2 ? p1 : p2;

    if (gastos.isEmpty) {
      return const Center(
        child: Text('No hay gastos en este rango.',
            style: TextStyle(color: Colors.black54)),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1.4),
                2: FlexColumnWidth(1.4),
              },
              children: [
                _filaHeader(p1.nombre, p2.nombre),
                for (final c in categorias)
                  _filaCategoria(c.nombre, monto(p1.id, c.nombre),
                      monto(p2.id, c.nombre)),
                _filaTotal(total1, total2),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: quienMas.color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            diff == 0
                ? 'Ambos gastaron lo mismo. 🎉'
                : 'Diferencia: ${quienMas.nombre} gastó ${_fmtMonto.format(diff)} más.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ],
    );
  }

  TableRow _filaHeader(String n1, String n2) {
    const s = TextStyle(fontWeight: FontWeight.bold);
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      children: [
        _celda('Categoría', estilo: s),
        _celda(n1, estilo: s, align: TextAlign.right),
        _celda(n2, estilo: s, align: TextAlign.right),
      ],
    );
  }

  TableRow _filaCategoria(String cat, double m1, double m2) {
    return TableRow(children: [
      _celda(cat),
      _celda(_fmtMonto.format(m1), align: TextAlign.right),
      _celda(_fmtMonto.format(m2), align: TextAlign.right),
    ]);
  }

  TableRow _filaTotal(double t1, double t2) {
    const s = TextStyle(fontWeight: FontWeight.bold);
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey.shade200),
      children: [
        _celda('Total', estilo: s),
        _celda(_fmtMonto.format(t1), estilo: s, align: TextAlign.right),
        _celda(_fmtMonto.format(t2), estilo: s, align: TextAlign.right),
      ],
    );
  }

  Widget _celda(String text,
      {TextStyle? estilo, TextAlign align = TextAlign.left}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      child: Text(text, style: estilo, textAlign: align),
    );
  }
}
