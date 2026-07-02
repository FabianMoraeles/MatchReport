import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gasto.dart';

/// CRUD y consultas de gastos sobre la colección `gastos` de Firestore.
class FirestoreService {
  FirestoreService({FirebaseFirestore? db})
      : _gastos = (db ?? FirebaseFirestore.instance).collection('gastos');

  final CollectionReference<Map<String, dynamic>> _gastos;

  /// Agrega un nuevo gasto a la colección.
  Future<void> agregarGasto(Gasto gasto) {
    return _gastos.add(gasto.toMap());
  }

  /// Actualiza un gasto existente.
  Future<void> actualizarGasto(String id, Gasto gasto) {
    return _gastos.doc(id).update(gasto.toMap());
  }

  /// Elimina un gasto por su id.
  Future<void> eliminarGasto(String id) {
    return _gastos.doc(id).delete();
  }

  /// Stream en tiempo real de todos los gastos, más recientes primero.
  Stream<List<Gasto>> gastosStream() {
    return _gastos
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Gasto.fromDoc).toList());
  }

  /// Consulta puntual de gastos dentro de un rango de fechas [desde, hasta].
  Future<List<Gasto>> gastosPorRango(DateTime desde, DateTime hasta) async {
    final snap = await _gastos
        .where('fecha',
            isGreaterThanOrEqualTo: Timestamp.fromDate(desde),
            isLessThanOrEqualTo: Timestamp.fromDate(hasta))
        .orderBy('fecha', descending: true)
        .get();
    return snap.docs.map(Gasto.fromDoc).toList();
  }
}
