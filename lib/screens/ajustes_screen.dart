import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/personas.dart';
import '../models/perfil.dart';
import '../services/image_util.dart';
import '../services/perfiles_service.dart';
import '../theme/mg_colors.dart';
import '../theme/temas.dart';
import '../widgets/perfil_avatar.dart';
import '../widgets/toast.dart';

class AjustesBody extends StatefulWidget {
  final List<Perfil> perfiles;
  final String activoId;

  const AjustesBody(
      {super.key, required this.perfiles, required this.activoId});

  @override
  State<AjustesBody> createState() => _AjustesBodyState();
}

class _AjustesBodyState extends State<AjustesBody> {
  final _service = PerfilesService();
  final _picker = ImagePicker();
  late TextEditingController _nombreCtrl;
  Timer? _debounce;
  bool _procesandoFoto = false;

  Perfil? get _yo => widget.perfiles.porId(widget.activoId);

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: _yo?.nombre ?? '');
  }

  @override
  void didUpdateWidget(covariant AjustesBody old) {
    super.didUpdateWidget(old);
    // Si cambió el usuario activo, refresca el campo de nombre.
    if (old.activoId != widget.activoId) {
      _nombreCtrl.text = _yo?.nombre ?? '';
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nombreCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar(Perfil nuevo) => _service.guardarPerfil(nuevo);

  void _onNombre(String v) {
    setState(() {}); // refresca el avatar/inicial
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), () {
      final yo = _yo;
      if (yo != null && v.trim().isNotEmpty) {
        _guardar(yo.copyWith(nombre: v.trim()));
      }
    });
  }

  Future<void> _elegirFoto(ImageSource source) async {
    try {
      final x = await _picker.pickImage(
          source: source, maxWidth: 1024, imageQuality: 90);
      if (x == null) return;
      setState(() => _procesandoFoto = true);
      final b64 = await imagenABase64(x);
      final yo = _yo;
      if (yo != null) await _guardar(yo.copyWith(fotoBase64: b64));
      if (!mounted) return;
      setState(() => _procesandoFoto = false);
      mostrarToast(context, 'Foto actualizada');
    } catch (e) {
      if (!mounted) return;
      setState(() => _procesandoFoto = false);
      mostrarToast(context, 'No se pudo cargar la imagen');
    }
  }

  void _menuFoto() {
    final mg = context.mg;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: mg.card,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.photo_library, color: mg.text2),
              title: Text('Elegir de la galería',
                  style: TextStyle(color: mg.text)),
              onTap: () {
                Navigator.pop(ctx);
                _elegirFoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_camera, color: mg.text2),
              title:
                  Text('Tomar una foto', style: TextStyle(color: mg.text)),
              onTap: () {
                Navigator.pop(ctx);
                _elegirFoto(ImageSource.camera);
              },
            ),
            if (_yo?.fotoBase64 != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Quitar foto',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  final yo = _yo;
                  if (yo != null) _guardar(yo.copyWith(fotoBase64: null));
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    final accent = Theme.of(context).colorScheme.primary;
    final yo = _yo;
    if (yo == null) {
      return Center(
        child: Text('Tu perfil ya no existe.',
            style: TextStyle(color: mg.text2)),
      );
    }
    final oscuro = PreferenciaTema.oscuro.value;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      children: [
        // Avatar + cámara
        Center(
          child: Column(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  _procesandoFoto
                      ? CircleAvatar(
                          radius: 46,
                          backgroundColor: yo.color.withValues(alpha: 0.3),
                          child: const CircularProgressIndicator(),
                        )
                      : PerfilAvatar(
                          nombre: _nombreCtrl.text,
                          color: yo.color,
                          fotoBase64: yo.fotoBase64,
                          radius: 46),
                  GestureDetector(
                    onTap: _procesandoFoto ? null : _menuFoto,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: mg.card2, width: 3),
                      ),
                      child: const Icon(Icons.photo_camera,
                          size: 17, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (yo.fotoBase64 != null)
                GestureDetector(
                  onTap: () => _guardar(yo.copyWith(fotoBase64: null)),
                  child: Text('Quitar foto',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: mg.text3)),
                )
              else
                Text('Editando tu perfil',
                    style: TextStyle(fontSize: 12.5, color: mg.text3)),
            ],
          ),
        ),
        const SizedBox(height: 26),

        // Nombre
        _card(mg, [
          _tituloSeccion('TU NOMBRE', mg),
          const SizedBox(height: 10),
          TextField(
            controller: _nombreCtrl,
            maxLength: 20,
            onChanged: _onNombre,
            textCapitalization: TextCapitalization.words,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w500, color: mg.text),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: mg.input,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
        ]),
        const SizedBox(height: 14),

        // Color
        _card(mg, [
          _tituloSeccion('COLOR DE TU INTERFAZ', mg),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final c in coloresPerfil)
                GestureDetector(
                  onTap: () => _guardar(yo.copyWith(color: c)),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c.toARGB32() == yo.color.toARGB32()
                            ? mg.text
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: c.toARGB32() == yo.color.toARGB32()
                        ? const Icon(Icons.check, color: Colors.white, size: 22)
                        : null,
                  ),
                ),
            ],
          ),
        ]),
        const SizedBox(height: 14),

        // Tema de la app
        _card(mg, [
          _tituloSeccion('TEMA DE LA APP', mg),
          const SizedBox(height: 6),
          for (final t in temasDisponibles) _opcionTema(t, mg, oscuro),
        ]),
        const SizedBox(height: 14),

        // Modo oscuro
        _card(mg, [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: mg.input,
                    borderRadius: BorderRadius.circular(11)),
                child: Icon(oscuro ? Icons.dark_mode : Icons.light_mode,
                    size: 22, color: mg.text2),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Modo oscuro',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: mg.text)),
                    Text(oscuro ? 'Activado' : 'Desactivado',
                        style: TextStyle(fontSize: 12.5, color: mg.text3)),
                  ],
                ),
              ),
              Switch(
                value: oscuro,
                activeThumbColor: Colors.white,
                activeTrackColor: accent,
                onChanged: (v) => PreferenciaTema.set(v),
              ),
            ],
          ),
        ], padding: 14),
      ],
    );
  }

  /// Opción de la lista de temas: vista previa (paleta + fuente del tema),
  /// nombre, descripción y check si está activo.
  Widget _opcionTema(TemaApp t, MgColors mg, bool oscuro) {
    final accent = Theme.of(context).colorScheme.primary;
    final sel = PreferenciaTema.temaId.value == t.id;
    final paleta = oscuro ? t.oscuro : t.claro;
    final acentoPreview = t.acentoFijo ?? accent;
    final fuentePreview = t
        .fuente(const TextTheme())
        .bodyMedium
        ?.copyWith(
            fontSize: 15, fontWeight: FontWeight.bold, color: paleta.text) ??
        TextStyle(
            fontSize: 15, fontWeight: FontWeight.bold, color: paleta.text);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: InkWell(
        onTap: () {
          PreferenciaTema.setTema(t.id);
          mostrarToast(context, 'Tema ${t.nombre} aplicado');
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: sel ? accent : mg.border,
              width: sel ? 2 : 1,
            ),
            color: sel ? accent.withValues(alpha: 0.06) : Colors.transparent,
          ),
          child: Row(
            children: [
              // Vista previa: fondo + card del tema con "Aa" en su fuente
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: paleta.bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: paleta.border),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 34,
                      height: 30,
                      decoration: BoxDecoration(
                        color: paleta.card,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: paleta.border),
                      ),
                      alignment: Alignment.center,
                      child: Text('Aa', style: fuentePreview),
                    ),
                    Positioned(
                      right: 5,
                      bottom: 5,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                            color: acentoPreview, shape: BoxShape.circle),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(t.icono, size: 18, color: sel ? accent : mg.text3),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.nombre,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: mg.text)),
                    Text(t.descripcion,
                        style: TextStyle(fontSize: 12.5, color: mg.text3)),
                  ],
                ),
              ),
              if (sel) Icon(Icons.check_circle, size: 22, color: accent),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(MgColors mg, List<Widget> children, {double padding = 18}) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: mg.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: mg.border),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _tituloSeccion(String t, MgColors mg) => Text(t,
      style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
          color: mg.text3));
}
