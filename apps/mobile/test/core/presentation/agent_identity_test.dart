import 'dart:math';

import 'package:docagents/core/presentation/agent_identity.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  group('initialsOf (CA-10)', () {
    test('primera letra de las dos primeras palabras, en mayúsculas', () {
      expect(initialsOf('Tienda Sofía'), 'TS');
      expect(initialsOf('soporte saas ágil'), 'SS');
      expect(initialsOf('jabones'), 'J');
    });

    test('ignora espacios extra', () {
      expect(initialsOf('  Tienda    Natural  '), 'TN');
    });

    test('respeta tildes, eñes y emojis', () {
      expect(initialsOf('ñandú café'), 'ÑC');
      expect(initialsOf('Óptica Élite'), 'ÓÉ');
      expect(initialsOf('😀 Tienda'), '😀T');
    });

    test('sin nombre → "?"', () {
      expect(initialsOf(''), '?');
      expect(initialsOf('   '), '?');
    });
  });

  group('avatarColorIndex (CA-10)', () {
    test('el mismo nombre da siempre el mismo color', () {
      expect(
        avatarColorIndex('Tienda Sofía'),
        avatarColorIndex('Tienda Sofía'),
      );
      expect(
        avatarColorIndex('  tienda sofía '),
        avatarColorIndex('Tienda Sofía'),
      );
    });

    test('siempre cae dentro de la paleta', () {
      for (final name in ['', 'a', 'Tienda', 'x' * 500, '😀😀😀']) {
        expect(
          avatarColorIndex(name),
          inInclusiveRange(0, avatarPalette.length - 1),
        );
      }
    });

    test('nombres distintos usan colores distintos (distribución)', () {
      final used = {
        for (final name in [
          'Tienda Natural',
          'Soporte SaaS',
          'Aerolínea Sol',
          'Jabones Sofía',
          'Óptica Élite',
          'Café Central',
          'Librería Luz',
          'Ferretería Don Juan',
        ])
          avatarColorIndex(name),
      };
      expect(used.length, greaterThanOrEqualTo(4));
    });

    test('todos los colores tienen contraste ≥ 4,5:1 con texto blanco', () {
      for (final color in avatarPalette) {
        expect(
          _contrast(color, const Color(0xFFFFFFFF)),
          greaterThanOrEqualTo(4.5),
          reason: color.toString(),
        );
      }
    });
  });
}
