import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/personas.dart';
import '../models/perfil.dart';

/// Lee y escribe los dos perfiles compartidos en `config/perfiles`, y guarda
/// localmente qué perfil corresponde a ESTE dispositivo.
class PerfilesService {
  PerfilesService({FirebaseFirestore? db})
      : _doc = (db ?? FirebaseFirestore.instance)
            .collection('config')
            .doc('perfiles');

  final DocumentReference<Map<String, dynamic>> _doc;

  /// Stream en tiempo real de los perfiles existentes (0, 1 o 2).
  Stream<List<Perfil>> perfilesStream() {
    return _doc.snapshots().map((snap) {
      final data = snap.data() ?? <String, dynamic>{};
      final lista = <Perfil>[];
      for (final slot in slots) {
        final raw = data[slot];
        if (raw is Map) {
          lista.add(Perfil.fromMap(slot, Map<String, dynamic>.from(raw)));
        }
      }
      return lista;
    });
  }

  /// Crea o actualiza un perfil (merge, no pisa el otro slot).
  Future<void> guardarPerfil(Perfil perfil) {
    return _doc.set({perfil.id: perfil.toMap()}, SetOptions(merge: true));
  }
}

/// Identidad local: qué perfil (A | B) es el dueño de este dispositivo.
class IdentidadLocal {
  static const _clave = 'miPerfilId';

  /// Se incrementa cuando cambia la identidad local, para que el gate recargue.
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static Future<String?> obtener() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_clave);
  }

  static Future<void> guardar(String slot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_clave, slot);
    version.value++;
  }

  static Future<void> limpiar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_clave);
    version.value++;
  }
}

/// Preferencia local de modo oscuro (por dispositivo, no se sincroniza).
class PreferenciaTema {
  static const _clave = 'darkMode';

  static final ValueNotifier<bool> oscuro = ValueNotifier<bool>(false);

  static Future<void> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    oscuro.value = prefs.getBool(_clave) ?? false;
  }

  static Future<void> set(bool valor) async {
    oscuro.value = valor;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_clave, valor);
  }
}
