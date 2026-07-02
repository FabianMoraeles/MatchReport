import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/personas.dart';
import '../models/perfil.dart';
import '../services/image_util.dart';
import '../services/perfiles_service.dart';
import '../theme/mg_colors.dart';
import '../widgets/color_picker.dart';
import '../widgets/perfil_avatar.dart';

/// Abre el formulario de perfil (crear o editar) como bottom sheet.
///
/// [slot] es el id del perfil (A | B). [actual] es el perfil existente si se
/// está editando. Si [marcarComoMio] es true, al guardar se registra este
/// perfil como la identidad local del dispositivo.
///
/// Devuelve `true` si se guardó.
Future<bool> abrirEditorPerfil(
  BuildContext context, {
  required String slot,
  Perfil? actual,
  bool marcarComoMio = false,
}) async {
  final res = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _EditarPerfilSheet(
      slot: slot,
      actual: actual,
      marcarComoMio: marcarComoMio,
    ),
  );
  return res ?? false;
}

class _EditarPerfilSheet extends StatefulWidget {
  final String slot;
  final Perfil? actual;
  final bool marcarComoMio;

  const _EditarPerfilSheet({
    required this.slot,
    required this.actual,
    required this.marcarComoMio,
  });

  @override
  State<_EditarPerfilSheet> createState() => _EditarPerfilSheetState();
}

class _EditarPerfilSheetState extends State<_EditarPerfilSheet> {
  final _service = PerfilesService();
  final _picker = ImagePicker();
  late final TextEditingController _nombreCtrl;
  late Color _color;
  String? _fotoBase64;
  bool _guardando = false;
  bool _procesandoFoto = false;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.actual?.nombre ?? '');
    _color = widget.actual?.color ?? colorDefaultDeSlot(widget.slot);
    _fotoBase64 = widget.actual?.fotoBase64;
  }

  Future<void> _elegirFoto(ImageSource source) async {
    try {
      final x = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 90,
      );
      if (x == null) return;
      setState(() => _procesandoFoto = true);
      final b64 = await imagenABase64(x);
      if (!mounted) return;
      setState(() {
        _fotoBase64 = b64;
        _procesandoFoto = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _procesandoFoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo cargar la imagen: $e')),
      );
    }
  }

  void _menuFoto() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de la galería'),
              onTap: () {
                Navigator.pop(ctx);
                _elegirFoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tomar una foto'),
              onTap: () {
                Navigator.pop(ctx);
                _elegirFoto(ImageSource.camera);
              },
            ),
            if (_fotoBase64 != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Quitar foto',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _fotoBase64 = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  bool get _valido => _nombreCtrl.text.trim().isNotEmpty;

  Future<void> _guardar() async {
    if (!_valido || _guardando) return;
    setState(() => _guardando = true);
    try {
      final perfil = Perfil(
        id: widget.slot,
        nombre: _nombreCtrl.text.trim(),
        color: _color,
        fotoBase64: _fotoBase64,
      );
      await _service.guardarPerfil(perfil);
      if (widget.marcarComoMio) {
        await IdentidadLocal.guardar(widget.slot);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar el perfil: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final esNuevo = widget.actual == null;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: mg.card,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                  color: mg.handle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(esNuevo ? 'Crear perfil' : 'Editar perfil',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Foto de perfil
            Center(
              child: GestureDetector(
                onTap: _procesandoFoto ? null : _menuFoto,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    _procesandoFoto
                        ? CircleAvatar(
                            radius: 48,
                            backgroundColor: _color.withValues(alpha: 0.3),
                            child: const CircularProgressIndicator(),
                          )
                        : PerfilAvatar(
                            nombre: _nombreCtrl.text,
                            color: _color,
                            fotoBase64: _fotoBase64,
                            radius: 48,
                          ),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: mg.card, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 18, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _procesandoFoto ? null : _menuFoto,
                child: Text(_fotoBase64 == null ? 'Agregar foto' : 'Cambiar foto'),
              ),
            ),
            const SizedBox(height: 12),

            const Text('Tu nombre',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _nombreCtrl,
              autofocus: esNuevo,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cómo quieres que te vean',
                filled: true,
                fillColor: mg.input,
                border: OutlineInputBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: mg.inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: mg.inputBorder),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Tu color',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ColorPicker(
              seleccionado: _color,
              onChanged: (c) => setState(() => _color = c),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _valido && !_guardando ? _guardar : null,
                style: FilledButton.styleFrom(
                  backgroundColor: _color,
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
    );
  }
}
