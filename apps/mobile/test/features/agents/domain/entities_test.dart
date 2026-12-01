import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:docagents/features/agents/domain/entities/upload_cancellation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Source.label muestra el archivo o la URL (CA-19)', () {
    final created = DateTime(2026, 11, 30);
    expect(
      Source(
        id: '1',
        type: SourceType.file,
        status: SourceStatus.pending,
        createdAt: created,
        fileName: 'catalogo.pdf',
      ).label,
      'catalogo.pdf',
    );
    expect(
      Source(
        id: '2',
        type: SourceType.url,
        status: SourceStatus.pending,
        createdAt: created,
        url: 'https://docs.ejemplo.com',
      ).label,
      'https://docs.ejemplo.com',
    );
  });

  group('UploadCancellation', () {
    test('avisa a los oyentes una sola vez', () {
      final cancellation = UploadCancellation();
      var calls = 0;
      cancellation.onCancel(() => calls++);
      cancellation
        ..cancel()
        ..cancel();
      expect(calls, 1);
      expect(cancellation.isCancelled, isTrue);
    });

    test('un oyente agregado después de cancelar se ejecuta de inmediato', () {
      final cancellation = UploadCancellation()..cancel();
      var called = false;
      cancellation.onCancel(() => called = true);
      expect(called, isTrue);
    });
  });
}
