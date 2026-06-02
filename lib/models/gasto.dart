import 'package:cloud_firestore/cloud_firestore.dart';

/// Un gasto individual registrado en Firestore.
///
/// Se guarda por [personaId] (slot A | B), no por nombre, para que renombrar un
/// perfil no afecte el historial ni los totales.
class Gasto {
  final String? id;
  final String personaId;
  final String categoria;
  final double monto;
  final String nota;
  final DateTime fecha;

  const Gasto({
    this.id,
    required this.personaId,
    required this.categoria,
    required this.monto,
    this.nota = '',
    required this.fecha,
  });

  /// Construye un [Gasto] desde un documento de Firestore.
  factory Gasto.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Gasto.fromMap(data, id: doc.id);
  }

  /// Construye un [Gasto] desde un mapa de datos.
  factory Gasto.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawFecha = map['fecha'];
    DateTime fecha;
    if (rawFecha is Timestamp) {
      fecha = rawFecha.toDate();
    } else if (rawFecha is String) {
      fecha = DateTime.tryParse(rawFecha) ?? DateTime.now();
    } else {
      fecha = DateTime.now();
    }

    return Gasto(
      id: id,
      personaId: (map['personaId'] ?? '') as String,
      categoria: (map['categoria'] ?? 'Otro') as String,
      monto: (map['monto'] as num?)?.toDouble() ?? 0.0,
      nota: (map['nota'] ?? '') as String,
      fecha: fecha,
    );
  }

  /// Serializa el gasto para guardarlo en Firestore.
  Map<String, dynamic> toMap() {
    return {
      'personaId': personaId,
      'categoria': categoria,
      'monto': monto,
      'nota': nota,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}
