import 'package:flutter/material.dart';

import '../constants/personas.dart';
import '../models/perfil.dart';
import '../services/perfiles_service.dart';
import '../widgets/perfil_avatar.dart';
import 'editar_perfil.dart';

/// Pantalla inicial: el usuario elige quién es en este dispositivo.
/// - Si un slot ya tiene perfil, puede reclamarlo ("Soy ...").
/// - Si está vacío, puede crear su perfil ahí.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PerfilesService();

    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<Perfil>>(
          stream: service.perfilesStream(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final perfiles = snapshot.data!;

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  Icon(Icons.favorite,
                      size: 56, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  const Text('Gastos Pareja',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('¿Quién eres en este dispositivo?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black54)),
                  const SizedBox(height: 40),
                  for (final slot in slots) ...[
                    _slotCard(context, slot, perfiles.porId(slot)),
                    const SizedBox(height: 16),
                  ],
                  const Spacer(),
                  const Text(
                    'Cada persona elige su propio perfil en su teléfono. '
                    'Los gastos se comparten entre ambos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.black45),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _slotCard(BuildContext context, String slot, Perfil? perfil) {
    final existe = perfil != null;
    final color = perfil?.color ?? colorDefaultDeSlot(slot);

    return Material(
      color: existe ? color.withValues(alpha: 0.15) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          if (existe) {
            // Reclamar perfil existente (este dispositivo es esa persona).
            await IdentidadLocal.guardar(slot);
          } else {
            // Crear perfil nuevo en este slot y marcarlo como mío.
            await abrirEditorPerfil(context, slot: slot, marcarComoMio: true);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: existe ? color : Colors.grey.shade300,
              width: existe ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              if (existe)
                PerfilAvatar(
                  nombre: perfil.nombre,
                  color: perfil.color,
                  fotoBase64: perfil.fotoBase64,
                  radius: 22,
                )
              else
                CircleAvatar(
                  radius: 22,
                  backgroundColor: color,
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  existe ? 'Soy ${perfil.nombre}' : 'Crear mi perfil',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}
