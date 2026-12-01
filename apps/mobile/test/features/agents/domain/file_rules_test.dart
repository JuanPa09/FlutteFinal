import 'package:docagents/features/agents/domain/entities/picked_file.dart';
import 'package:docagents/features/agents/domain/validators/file_rules.dart';
import 'package:flutter_test/flutter_test.dart';

PickedFile file(String name, int size) =>
    PickedFile(name: name, path: '/tmp/$name', sizeBytes: size);

void main() {
  test('acepta los formatos permitidos sin importar mayúsculas', () {
    for (final name in [
      'a.pdf',
      'B.PDF',
      'c.txt',
      'd.md',
      'e.markdown',
      'f.csv',
    ]) {
      expect(FileRules.rejectionFor(file(name, 10)), isNull, reason: name);
    }
  });

  test('CA-12: rechaza otros formatos', () {
    for (final name in ['foto.jpg', 'tabla.xlsx', 'sin-extension', '.pdf']) {
      expect(
        FileRules.rejectionFor(file(name, 10)),
        FileRules.unsupportedTypeMessage,
        reason: name,
      );
    }
  });

  test('CA-13: rechaza archivos de más de 20 MB', () {
    expect(FileRules.rejectionFor(file('a.pdf', FileRules.maxBytes)), isNull);
    expect(
      FileRules.rejectionFor(file('a.pdf', FileRules.maxBytes + 1)),
      FileRules.tooLargeMessage,
    );
  });

  test('rechaza archivos vacíos', () {
    expect(FileRules.rejectionFor(file('a.txt', 0)), FileRules.emptyMessage);
  });
}
