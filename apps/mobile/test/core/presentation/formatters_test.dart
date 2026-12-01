import 'package:docagents/core/presentation/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 30, 15, 0);

  group('formatRelativeDate', () {
    test('momentos recientes', () {
      expect(
        formatRelativeDate(now.subtract(const Duration(seconds: 20)), now: now),
        'hace un momento',
      );
      expect(
        formatRelativeDate(now.subtract(const Duration(minutes: 5)), now: now),
        'hace 5 min',
      );
      expect(
        formatRelativeDate(now.subtract(const Duration(hours: 3)), now: now),
        'hace 3 h',
      );
    });

    test('ayer y fechas antiguas', () {
      expect(formatRelativeDate(DateTime(2026, 11, 29, 20), now: now), 'ayer');
      expect(
        formatRelativeDate(DateTime(2026, 11, 2, 8), now: now),
        '02/11/2026',
      );
    });
  });

  test('formatSourceCount', () {
    expect(formatSourceCount(0), 'Sin fuentes');
    expect(formatSourceCount(1), '1 fuente');
    expect(formatSourceCount(7), '7 fuentes');
  });

  test('formatBytes usa coma decimal', () {
    expect(formatBytes(512), '512 B');
    expect(formatBytes(2048), '2,0 KB');
    expect(formatBytes(1536 * 1024), '1,5 MB');
  });

  test('formatDate', () {
    expect(formatDate(DateTime(2026, 1, 5)), '05/01/2026');
  });

  group('formatPrice', () {
    test('usa el símbolo de la moneda y coma decimal', () {
      expect(formatPrice('25.00', 'GTQ'), 'Q 25,00');
      expect(formatPrice('1250.50', 'USD'), '\$ 1.250,50');
      expect(formatPrice('10.00', 'EUR'), '€ 10,00');
    });

    test('sin moneda muestra solo el número', () {
      expect(formatPrice('12.50', null), '12,50');
    });
  });
}
