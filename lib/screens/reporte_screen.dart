import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/categorias.dart';
import '../models/gasto.dart';
import '../models/perfil.dart';
import '../services/firestore_service.dart';
import '../theme/mg_colors.dart';

enum _Preset { semana, mes, dias30, personalizado }

class ReporteBody extends StatefulWidget {
  final List<Perfil> perfiles;

  const ReporteBody({super.key, required this.perfiles});

  @override
  State<ReporteBody> createState() => _ReporteBodyState();
}

class _ReporteBodyState extends State<ReporteBody> {
  final _service = FirestoreService();

  _Preset _preset = _Preset.mes;
  late DateTime _desde;
  late DateTime _hasta;
  Future<List<Gasto>>? _future;

  @override
  void initState() {
    super.initState();
    _aplicar(_Preset.mes);
  }

  DateTime get _maxFecha {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day, 23, 59, 59);
  }

  void _aplicar(_Preset p) {
    final now = DateTime.now();
    switch (p) {
      case _Preset.semana:
        final ini = now.subtract(Duration(days: now.weekday - 1));
        _desde = DateTime(ini.year, ini.month, ini.day);
        _hasta = _maxFecha;
        break;
      case _Preset.mes:
        _desde = DateTime(now.year, now.month, 1);
        final fin = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        _hasta = fin.isAfter(_maxFecha) ? _maxFecha : fin;
        break;
      case _Preset.dias30:
        _desde = DateTime(now.year, now.month, now.day)
            .subtract(const Duration(days: 29));
        _hasta = _maxFecha;
        break;
      case _Preset.personalizado:
        if (_hasta.isAfter(_maxFecha)) _hasta = _maxFecha;
        if (_desde.isAfter(_hasta)) {
          _desde = DateTime(_hasta.year, _hasta.month, _hasta.day);
        }
        break;
    }
    setState(() {
      _preset = p;
      _future = _service.gastosPorRango(_desde, _hasta);
    });
  }

  Future<void> _elegirDesde() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _desde.isAfter(_hasta) ? _hasta : _desde,
      firstDate: DateTime(2020),
      lastDate: _hasta,
      locale: const Locale('es'),
      helpText: 'Fecha de inicio',
    );
    if (picked != null) {
      setState(() {
        _desde = DateTime(picked.year, picked.month, picked.day);
        _preset = _Preset.personalizado;
        _future = _service.gastosPorRango(_desde, _hasta);
      });
    }
  }

  Future<void> _elegirHasta() async {
    var ini = _hasta;
    if (ini.isAfter(_maxFecha)) ini = _maxFecha;
    if (ini.isBefore(_desde)) ini = _desde;
    final picked = await showDatePicker(
      context: context,
      initialDate: ini,
      firstDate: _desde,
      lastDate: _maxFecha,
      locale: const Locale('es'),
      helpText: 'Fecha de fin',
    );
    if (picked != null) {
      setState(() {
        _hasta = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
        _preset = _Preset.personalizado;
        _future = _service.gastosPorRango(_desde, _hasta);
      });
    }
  }

  String _cmp(double n) =>
      n >= 1000 ? 'Q${(n / 1000).toStringAsFixed(1)}K' : 'Q${n.round()}';

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    final fmt = DateFormat('d/MM/yyyy', 'es');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
      children: [
        // Chips de preset
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip('Esta semana', _Preset.semana, mg),
              const SizedBox(width: 8),
              _chip('Este mes', _Preset.mes, mg),
              const SizedBox(width: 8),
              _chip('Últimos 30 días', _Preset.dias30, mg),
              const SizedBox(width: 8),
              _chip('Personalizado', _Preset.personalizado, mg),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(Icons.calendar_today, size: 16, color: mg.text3),
            const SizedBox(width: 8),
            Text('${fmt.format(_desde)} – ${fmt.format(_hasta)}',
                style: TextStyle(fontSize: 12.5, color: mg.text3)),
          ],
        ),
        if (_preset == _Preset.personalizado) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _pickerBtn('Desde', _desde, _elegirDesde, mg)),
              const SizedBox(width: 12),
              Expanded(child: _pickerBtn('Hasta', _hasta, _elegirHasta, mg)),
            ],
          ),
        ],
        const SizedBox(height: 18),
        FutureBuilder<List<Gasto>>(
          future: _future,
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(child: Text('Error: ${snap.error}'));
            }
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return _tabla(snap.data!, mg);
          },
        ),
      ],
    );
  }

  Widget _tabla(List<Gasto> gastos, MgColors mg) {
    if (widget.perfiles.length < 2) {
      return _caja(mg, Icons.group_off,
          'La comparación aparece cuando ambas personas tienen perfil.');
    }
    final p1 = widget.perfiles[0];
    final p2 = widget.perfiles[1];

    double suma(String id, String? cat) => gastos
        .where((g) =>
            g.personaId == id && (cat == null || g.categoria == cat))
        .fold(0.0, (s, g) => s + g.monto);

    final filas = <Map<String, dynamic>>[];
    for (final c in categorias) {
      final j = suma(p1.id, c.nombre);
      final n = suma(p2.id, c.nombre);
      if (j + n > 0) filas.add({'cat': c, 'j': j, 'n': n});
    }
    filas.sort((a, b) =>
        ((b['j'] as double) + (b['n'] as double))
            .compareTo((a['j'] as double) + (a['n'] as double)));

    if (filas.isEmpty) {
      return _caja(mg, Icons.search_off, 'No hay gastos en este rango');
    }

    final jTot = suma(p1.id, null);
    final nTot = suma(p2.id, null);

    Widget numCell(String txt, Color color, {bool bold = false}) => SizedBox(
          width: 58,
          child: Text(txt,
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: bold ? FontWeight.bold : FontWeight.w500,
                  color: color)),
        );

    return Container(
      decoration: BoxDecoration(
        color: mg.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: mg.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Encabezado
          Container(
            color: mg.tableHead,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text('CATEGORÍA',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                          color: mg.text3)),
                ),
                _headCell(p1.nombre, p1.color),
                _headCell(p2.nombre, p2.color),
                SizedBox(
                  width: 58,
                  child: Text('TOTAL',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                          color: mg.text3)),
                ),
              ],
            ),
          ),
          // Filas
          for (var i = 0; i < filas.length; i++)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: i.isOdd ? mg.rowAlt : mg.card,
                border: Border(top: BorderSide(color: mg.border2)),
              ),
              child: Builder(builder: (_) {
                final c = filas[i]['cat'] as Categoria;
                final j = filas[i]['j'] as double;
                final n = filas[i]['n'] as double;
                return Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(c.icono, size: 19, color: c.color),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(c.nombre,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 13.5, color: mg.text)),
                          ),
                        ],
                      ),
                    ),
                    numCell(_cmp(j), p1.color),
                    numCell(_cmp(n), p2.color),
                    numCell(_cmp(j + n), mg.text, bold: true),
                  ],
                );
              }),
            ),
          // Total
          Container(
            color: mg.totalRow,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Text('TOTAL',
                      style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: mg.text)),
                ),
                numCell(_cmp(jTot), p1.color, bold: true),
                numCell(_cmp(nTot), p2.color, bold: true),
                numCell(_cmp(jTot + nTot), mg.text, bold: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headCell(String name, Color color) => SizedBox(
        width: 58,
        child: Text(name,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold, color: color)),
      );

  Widget _caja(MgColors mg, IconData icon, String texto) => Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: mg.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: mg.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 48, color: mg.border),
            const SizedBox(height: 10),
            Text(texto,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: mg.text2)),
          ],
        ),
      );

  Widget _chip(String label, _Preset p, MgColors mg) {
    final accent = Theme.of(context).colorScheme.primary;
    final sel = _preset == p;
    return GestureDetector(
      onTap: () => _aplicar(p),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? accent : mg.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: sel ? accent : mg.border),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: sel ? Colors.white : mg.text2)),
      ),
    );
  }

  Widget _pickerBtn(
      String label, DateTime fecha, VoidCallback onTap, MgColors mg) {
    final fmt = DateFormat('d MMM yyyy', 'es');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: mg.input,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: mg.inputBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: mg.text3)),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: mg.text2),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(fmt.format(fecha),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: mg.text)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
