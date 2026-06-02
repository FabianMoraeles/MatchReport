import 'package:flutter/material.dart';

import '../models/perfil.dart';
import '../services/perfiles_service.dart';
import '../widgets/perfil_avatar.dart';
import 'editar_perfil.dart';

/// Pantalla de "Mi perfil": editar nombre/color propio o cambiar de identidad.
class PerfilScreen extends StatelessWidget {
  final String miPerfilId;

  const PerfilScreen({super.key, required this.miPerfilId});

  @override
  Widget build(BuildContext context) {
    final service = PerfilesService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi perfil',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: StreamBuilder<List<Perfil>>(
        stream: service.perfilesStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final perfiles = snapshot.data!;
          final yo = perfiles.porId(miPerfilId);

          if (yo == null) {
            return const Center(
              child: Text('Tu perfil ya no existe.',
                  style: TextStyle(color: Colors.black54)),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Column(
                  children: [
                    PerfilAvatar(
                      nombre: yo.nombre,
                      color: yo.color,
                      fotoBase64: yo.fotoBase64,
                      radius: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(yo.nombre,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    const Text('Este eres tú en este dispositivo',
                        style:
                            TextStyle(fontSize: 13, color: Colors.black54)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit),
                      title: const Text('Editar nombre y color'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => abrirEditorPerfil(
                        context,
                        slot: yo.id,
                        actual: yo,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.switch_account),
                      title: const Text('Cambiar de persona'),
                      subtitle: const Text(
                          'Volver a elegir quién eres en este dispositivo'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _confirmarCambio(context),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmarCambio(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambiar de persona'),
        content: const Text(
            'Volverás a la pantalla para elegir quién eres. Los perfiles y '
            'gastos no se borran.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Continuar')),
        ],
      ),
    );
    if (ok == true) {
      await IdentidadLocal.limpiar();
      // El gate (AppGate) detecta el cambio y muestra el onboarding.
      if (context.mounted) Navigator.of(context).maybePop();
    }
  }
}
