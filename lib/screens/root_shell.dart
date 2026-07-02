import 'package:flutter/material.dart';

import '../constants/personas.dart';
import '../models/perfil.dart';
import '../services/perfiles_service.dart';
import '../theme/mg_colors.dart';
import '../widgets/perfil_avatar.dart';
import 'ajustes_screen.dart';
import 'editar_perfil.dart';
import 'gasto_sheet.dart';
import 'historial_screen.dart';
import 'home_screen.dart';
import 'reporte_screen.dart';

class RootShell extends StatefulWidget {
  final List<Perfil> perfiles;
  final String activoId;

  const RootShell({super.key, required this.perfiles, required this.activoId});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _tab = 0;

  static const _titulos = ['Gastos Pareja', 'Reporte', 'Historial', 'Mi perfil'];

  void _irATab(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final mg = context.mg;
    final showFab = _tab == 0 || _tab == 2;

    final bodies = [
      HomeBody(
          perfiles: widget.perfiles,
          activoId: widget.activoId,
          irATab: _irATab),
      ReporteBody(perfiles: widget.perfiles),
      HistorialBody(perfiles: widget.perfiles, activoId: widget.activoId),
      AjustesBody(perfiles: widget.perfiles, activoId: widget.activoId),
    ];

    return Scaffold(
      backgroundColor: mg.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(mg),
            Expanded(child: IndexedStack(index: _tab, children: bodies)),
          ],
        ),
      ),
      bottomNavigationBar: _bottomNav(mg),
      floatingActionButton: showFab
          ? FloatingActionButton(
              onPressed: () => abrirGastoSheet(
                context,
                perfiles: widget.perfiles,
                activoId: widget.activoId,
              ),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.add, size: 26, color: Colors.white),
            )
          : null,
    );
  }

  Widget _header(MgColors mg) {
    final activo = widget.perfiles.porId(widget.activoId);
    return Container(
      height: 60,
      padding: const EdgeInsets.only(left: 20, right: 8),
      decoration: BoxDecoration(
        color: mg.card2,
        border: Border(bottom: BorderSide(color: mg.border2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(_titulos[_tab],
                style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                    color: mg.text)),
          ),
          if (activo != null) _userMenu(mg, activo),
        ],
      ),
    );
  }

  Widget _userMenu(MgColors mg, Perfil activo) {
    final slotsVacios =
        slots.where((s) => widget.perfiles.porId(s) == null).toList();

    return PopupMenuButton<String>(
      offset: const Offset(0, 50),
      color: mg.menu,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (v) async {
        if (v == 'perfil') {
          _irATab(3);
        } else if (v.startsWith('switch:')) {
          await IdentidadLocal.guardar(v.substring(7));
        } else if (v.startsWith('add:')) {
          await abrirEditorPerfil(context,
              slot: v.substring(4), marcarComoMio: true);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          height: 30,
          child: Text('SESIÓN ACTIVA',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.4,
                  color: mg.text3)),
        ),
        for (final p in widget.perfiles)
          PopupMenuItem<String>(
            value: 'switch:${p.id}',
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration:
                      BoxDecoration(color: p.color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(p.nombre,
                        style: TextStyle(fontSize: 15, color: mg.text))),
                if (p.id == widget.activoId)
                  Icon(Icons.check, size: 20, color: p.color),
              ],
            ),
          ),
        for (final s in slotsVacios)
          PopupMenuItem<String>(
            value: 'add:$s',
            child: Row(
              children: [
                Icon(Icons.person_add, size: 18, color: mg.text2),
                const SizedBox(width: 12),
                Text('Agregar persona',
                    style: TextStyle(fontSize: 15, color: mg.text)),
              ],
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'perfil',
          child: Row(
            children: [
              Icon(Icons.settings, size: 20, color: mg.text2),
              const SizedBox(width: 12),
              Text('Mi perfil',
                  style: TextStyle(fontSize: 15, color: mg.text)),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(activo.nombre,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: mg.text2)),
            const SizedBox(width: 8),
            PerfilAvatar(
              nombre: activo.nombre,
              color: activo.color,
              fotoBase64: activo.fotoBase64,
              radius: 17,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomNav(MgColors mg) {
    final accent = Theme.of(context).colorScheme.primary;
    const items = [
      ['Inicio', Icons.home_outlined, Icons.home],
      ['Reporte', Icons.bar_chart_outlined, Icons.bar_chart],
      ['Historial', Icons.history, Icons.history],
      ['Ajustes', Icons.settings_outlined, Icons.settings],
    ];

    return Container(
      decoration: BoxDecoration(
        color: mg.card2,
        border: Border(top: BorderSide(color: mg.border2)),
      ),
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => _irATab(i),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 54,
                          height: 30,
                          decoration: BoxDecoration(
                            color: _tab == i
                                ? accent.withValues(alpha: 0.13)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Icon(
                            _tab == i
                                ? items[i][2] as IconData
                                : items[i][1] as IconData,
                            size: 22,
                            color: _tab == i ? accent : mg.text2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(items[i][0] as String,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: _tab == i
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: _tab == i ? mg.text : mg.text2)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
