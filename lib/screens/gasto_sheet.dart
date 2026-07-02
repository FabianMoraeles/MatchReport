import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../constants/categorias.dart';
import '../models/gasto.dart';
import '../models/perfil.dart';
import '../services/firestore_service.dart';
import '../theme/mg_colors.dart';
import '../widgets/toast.dart';

/// Abre el formulario de nuevo gasto (o edición si se pasa [gastoExistente]).
Future<void> abrirGastoSheet(
  BuildContext context, {
  required List<Perfil> perfiles,
  required String activoId,
  Gasto? gastoExistente,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _GastoSheet(
      perfiles: perfiles,
      activoId: activoId,
      gastoExistente: gastoExistente,
    ),
  );
}

class _GastoSheet extends StatefulWidget {
  final List<Perfil> perfiles;
  final String activoId;
  final Gasto? gastoExistente;

  const _GastoSheet({
    required this.perfiles,
    required this.activoId,
    required this.gastoExistente,
  });

  @override
  State<_GastoSheet> createState() => _GastoSheetState();
}

class _GastoSheetState extends State<_GastoSheet> {
  final _service = FirestoreService();
  final _montoCtrl = TextEditingController();
  final _notaCtrl = TextEditingController();

  late String _personaId;
  String? _categoria;
  late DateTime _fecha;
  bool _guardando = false;

  bool get _esEdicion => widget.gastoExistente != null;

  @override
  void initState() {
    super.initState();
    final g = widget.gastoExistente;
    _personaId = g?.personaId ?? widget.activoId;
    _categoria = g?.categoria;
    _fecha = g?.fecha ?? DateTime.now();
    if (g != null) {
      _montoCtrl.text = g.monto.toStringAsFixed(2);
      _notaCtrl.text = g.nota;
    }
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    _notaCtrl.dispose();
    super.dispose();
  }

  double get _monto =>
      double.tryParse(_montoCtrl.text.replaceAll(',', '.')) ?? 0.0;

  bool get _valido => _categoria != null && _monto > 0;

  Future<void> _elegirFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('es'),
    );
    if (picked != null) setState(() => _fecha = picked);
  }

  Future<void> _guardar() async {
    if (!_valido || _guardando) return;
    setState(() => _guardando = true);
    try {
      final gasto = Gasto(
        personaId: _personaId,
        categoria: _categoria!,
        monto: _monto,
        nota: _notaCtrl.text.trim(),
        fecha: _fecha,
      );
      if (_esEdicion) {
        await _service.actualizarGasto(widget.gastoExistente!.id!, gasto);
      } else {
        await _service.agregarGasto(gasto);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      mostrarToast(context, _esEdicion ? 'Gasto actualizado' : 'Gasto guardado');
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarToast(context, 'Error al guardar');
    }
  }

  Future<void> _eliminar() async {
    final id = widget.gastoExistente?.id;
    if (id == null) return;
    setState(() => _guardando = true);
    try {
      await _service.eliminarGasto(id);
      if (!mounted) return;
      Navigator.of(context).pop();
      mostrarToast(context, 'Gasto eliminado');
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarToast(context, 'Error al eliminar');
    }
  }

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    final accent = Theme.of(context).colorScheme.primary;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final fmtFecha = DateFormat('d MMM yyyy', 'es');

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: mg.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                    color: mg.handle,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(_esEdicion ? 'Editar gasto' : 'Nuevo gasto',
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: mg.text)),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration:
                          BoxDecoration(color: mg.close, shape: BoxShape.circle),
                      child: Icon(Icons.close, size: 20, color: mg.text2),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: mg.border2),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('¿Quién gasta?', mg),
                    Row(
                      children: [
                        for (var i = 0; i < widget.perfiles.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(child: _personaBtn(widget.perfiles[i])),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),

                    _label('Categoría', mg),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 3.4,
                      children: [
                        for (final c in categorias) _catChip(c, mg),
                      ],
                    ),
                    const SizedBox(height: 24),

                    _label('Monto', mg),
                    Container(
                      height: 58,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: mg.input,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: mg.inputBorder),
                      ),
                      child: Row(
                        children: [
                          Text('Q',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: mg.text3)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _montoCtrl,
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.,]')),
                              ],
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: mg.text),
                              decoration: const InputDecoration(
                                  hintText: '0.00',
                                  border: InputBorder.none,
                                  isCollapsed: true),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    _label('Fecha', mg),
                    InkWell(
                      onTap: _elegirFecha,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: 54,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: mg.input,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: mg.inputBorder),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 20, color: mg.text2),
                            const SizedBox(width: 12),
                            Text(fmtFecha.format(_fecha),
                                style: TextStyle(fontSize: 15, color: mg.text)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: _label('Nota (opcional)', mg)),
                        Text('${_notaCtrl.text.length}/100',
                            style: TextStyle(fontSize: 12, color: mg.text4)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _notaCtrl,
                      maxLength: 100,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(fontSize: 15, color: mg.text),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Ej. Almuerzo en…',
                        filled: true,
                        fillColor: mg.input,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: mg.inputBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: mg.inputBorder),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _valido && !_guardando ? _guardar : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26)),
                        ),
                        child: _guardando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text(
                                _esEdicion ? 'Guardar cambios' : 'Guardar gasto',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_esEdicion)
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: TextButton.icon(
                          onPressed: _guardando ? null : _eliminar,
                          icon: const Icon(Icons.delete, size: 20),
                          label: const Text('Eliminar gasto',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold)),
                          style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFD32F2F)),
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: mg.text2,
                            side: BorderSide(color: mg.inputBorder, width: 2),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25)),
                          ),
                          child: const Text('Cancelar',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text, MgColors mg) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: mg.text)),
      );

  Widget _personaBtn(Perfil p) {
    final sel = _personaId == p.id;
    return InkWell(
      onTap: () => setState(() => _personaId = p.id),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: sel ? p.color : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.color, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: sel ? Colors.white : p.color,
                  shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(p.nombre,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: sel ? Colors.white : p.color)),
          ],
        ),
      ),
    );
  }

  Widget _catChip(Categoria c, MgColors mg) {
    final sel = _categoria == c.nombre;
    return InkWell(
      onTap: () => setState(() => _categoria = sel ? null : c.nombre),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: sel ? c.color : c.color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: sel ? c.color : c.color.withValues(alpha: 0.33)),
        ),
        child: Row(
          children: [
            Icon(c.icono, size: 20, color: sel ? Colors.white : c.color),
            const SizedBox(width: 8),
            Flexible(
              child: Text(c.nombre,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: sel ? Colors.white : c.color)),
            ),
          ],
        ),
      ),
    );
  }
}
