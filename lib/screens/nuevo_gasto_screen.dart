import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../constants/categorias.dart';
import '../models/gasto.dart';
import '../models/perfil.dart';
import '../services/firestore_service.dart';
import '../widgets/categoria_chip.dart';

/// Abre el formulario de nuevo gasto como modal bottom sheet.
Future<void> abrirNuevoGasto(
  BuildContext context, {
  required List<Perfil> perfiles,
  required String miPerfilId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => NuevoGastoSheet(perfiles: perfiles, miPerfilId: miPerfilId),
  );
}

class NuevoGastoSheet extends StatefulWidget {
  final List<Perfil> perfiles;
  final String miPerfilId;

  const NuevoGastoSheet({
    super.key,
    required this.perfiles,
    required this.miPerfilId,
  });

  @override
  State<NuevoGastoSheet> createState() => _NuevoGastoSheetState();
}

class _NuevoGastoSheetState extends State<NuevoGastoSheet> {
  final _service = FirestoreService();
  final _montoCtrl = TextEditingController();
  final _notaCtrl = TextEditingController();

  late String? _personaId; // por defecto, yo
  String? _categoria;
  DateTime _fecha = DateTime.now();
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    // Por defecto registro el gasto como mío.
    _personaId =
        widget.perfiles.porId(widget.miPerfilId) != null ? widget.miPerfilId : null;
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    _notaCtrl.dispose();
    super.dispose();
  }

  double get _monto =>
      double.tryParse(_montoCtrl.text.replaceAll(',', '.')) ?? 0.0;

  bool get _valido =>
      _personaId != null && _categoria != null && _monto > 0;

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
      await _service.agregarGasto(Gasto(
        personaId: _personaId!,
        categoria: _categoria!,
        monto: _monto,
        nota: _notaCtrl.text.trim(),
        fecha: _fecha,
      ));
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gasto guardado ✅')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final fmtFecha = DateFormat('d MMM yyyy', 'es');

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF5F5F5),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text('Nuevo gasto',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              // 1. ¿Quién gasta?
              const _Label('¿Quién gasta?'),
              Row(
                children: [
                  for (var i = 0; i < widget.perfiles.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: _personaToggle(widget.perfiles[i])),
                  ],
                ],
              ),
              const SizedBox(height: 20),

              // 2. Categoría
              const _Label('Categoría'),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.2,
                children: [
                  for (final c in categorias)
                    CategoriaChip(
                      categoria: c,
                      seleccionada: _categoria == c.nombre,
                      onTap: () => setState(() => _categoria =
                          _categoria == c.nombre ? null : c.nombre),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // 3. Monto
              const _Label('Monto'),
              TextField(
                controller: _montoCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  prefixText: 'Q ',
                  prefixStyle: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                  hintText: '0.00',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 4. Nota
              const _Label('Nota'),
              TextField(
                controller: _notaCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Descripción opcional...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 5. Fecha
              const _Label('Fecha'),
              OutlinedButton.icon(
                onPressed: _elegirFecha,
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text(fmtFecha.format(_fecha)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  alignment: Alignment.centerLeft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // 6. Guardar
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _valido && !_guardando ? _guardar : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _guardando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Guardar',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _personaToggle(Perfil p) {
    final activo = _personaId == p.id;
    return InkWell(
      onTap: () => setState(() => _personaId = activo ? null : p.id),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: activo ? p.color : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: activo ? p.color : Colors.grey.shade300,
            width: activo ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            p.nombre,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: activo ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    );
  }
}
