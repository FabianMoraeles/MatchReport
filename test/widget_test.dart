// Pruebas unitarias de los modelos Gasto y Perfil, y los catálogos.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gastos/constants/categorias.dart';
import 'package:gastos/constants/personas.dart';
import 'package:gastos/models/gasto.dart';
import 'package:gastos/models/perfil.dart';
import 'package:gastos/theme/temas.dart';

void main() {
  group('Gasto', () {
    test('toMap serializa por personaId y fecha como Timestamp', () {
      final fecha = DateTime(2025, 6, 1);
      final g = Gasto(
        personaId: slotA,
        categoria: 'Comida',
        monto: 150.0,
        nota: 'Almuerzo',
        fecha: fecha,
      );

      final map = g.toMap();
      expect(map['personaId'], slotA);
      expect(map['monto'], 150.0);
      expect(map['fecha'], isA<Timestamp>());
      expect((map['fecha'] as Timestamp).toDate(), fecha);
    });

    test('fromMap acepta Timestamp y String en la fecha', () {
      final fecha = DateTime(2025, 6, 1);

      final desdeTs = Gasto.fromMap({
        'personaId': slotB,
        'categoria': 'Salud',
        'monto': 75,
        'fecha': Timestamp.fromDate(fecha),
      });
      expect(desdeTs.personaId, slotB);
      expect(desdeTs.monto, 75.0);
      expect(desdeTs.fecha, fecha);

      final desdeStr = Gasto.fromMap({
        'personaId': slotB,
        'categoria': 'Salud',
        'monto': 75,
        'fecha': fecha.toIso8601String(),
      });
      expect(desdeStr.fecha, fecha);
    });
  });

  group('Perfil', () {
    test('round-trip toMap/fromMap conserva nombre, color y foto', () {
      const p = Perfil(
        id: slotA,
        nombre: 'Jost',
        color: Color(0xFF4FC3F7),
        fotoBase64: 'QUJD', // "ABC" en base64
      );
      final map = p.toMap();
      final back = Perfil.fromMap(slotA, map);
      expect(back.nombre, 'Jost');
      expect(back.color.toARGB32(), 0xFF4FC3F7);
      expect(back.fotoBase64, 'QUJD');
    });

    test('foto vacía o ausente se normaliza a null', () {
      expect(Perfil.fromMap(slotA, {'nombre': 'X'}).fotoBase64, isNull);
      expect(
          Perfil.fromMap(slotA, {'nombre': 'X', 'foto': ''}).fotoBase64, isNull);
    });

    test('copyWith conserva u omite la foto según el centinela', () {
      const p =
          Perfil(id: slotA, nombre: 'Jost', color: Color(0xFF2E7D32), fotoBase64: 'QUJD');

      // Cambiar solo el nombre conserva la foto.
      expect(p.copyWith(nombre: 'Jose').fotoBase64, 'QUJD');
      // Pasar null borra la foto.
      expect(p.copyWith(fotoBase64: null).fotoBase64, isNull);
      // Cambiar color conserva la foto.
      expect(p.copyWith(color: const Color(0xFFD32F2F)).fotoBase64, 'QUJD');
    });

    test('PerfilesLista resuelve nombre y color por id', () {
      final lista = [
        const Perfil(id: slotA, nombre: 'Jost', color: Color(0xFF4FC3F7)),
        const Perfil(id: slotB, nombre: 'Mari', color: Color(0xFFF48FB1)),
      ];
      expect(lista.nombreDe(slotA), 'Jost');
      expect(lista.nombreDe(slotB), 'Mari');
      expect(lista.nombreDe('X'), 'Sin perfil');
      expect(lista.porId('X'), isNull);
    });
  });

  group('Catálogos', () {
    test('categoriaPorNombre usa "Otro" como fallback', () {
      expect(categoriaPorNombre('Comida').nombre, 'Comida');
      expect(categoriaPorNombre('Inexistente').nombre, 'Otro');
    });
  });

  group('Temas', () {
    test('los ids de tema son únicos y hay varios disponibles', () {
      final ids = temasDisponibles.map((t) => t.id).toSet();
      expect(ids.length, temasDisponibles.length);
      expect(temasDisponibles.length, greaterThanOrEqualTo(6));
    });

    test('temaPorId resuelve y usa "elegante" como fallback', () {
      expect(temaPorId('adorable').nombre, 'Adorable');
      expect(temaPorId('retro').acentoFijo, isNotNull);
      expect(temaPorId('no-existe').id, 'elegante');
    });
  });
}
