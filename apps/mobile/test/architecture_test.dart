import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// CLAUDE.md §4: `domain` no importa Flutter ni paquetes de red.
void main() {
  const forbidden = [
    'package:flutter/',
    'package:dio/',
    'package:flutter_riverpod/',
    'package:flutter_secure_storage/',
    'package:go_router/',
    'dart:io',
    'dart:ui',
  ];

  final domainFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) => f.path.contains(
          '${Platform.pathSeparator}domain${Platform.pathSeparator}',
        ),
      )
      .where((f) => f.path.endsWith('.dart'));

  test('existe al menos un archivo de dominio', () {
    expect(domainFiles, isNotEmpty);
  });

  for (final file in domainFiles) {
    test('${file.path} no depende de Flutter ni de red', () {
      final imports = file.readAsLinesSync().where(
        (line) => line.startsWith('import '),
      );
      for (final line in imports) {
        for (final prefix in forbidden) {
          expect(line.contains("'$prefix"), isFalse, reason: line);
        }
      }
    });
  }
}
