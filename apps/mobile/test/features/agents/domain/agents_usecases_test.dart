import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/domain/usecases/agents_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';

void main() {
  late MockAgentsRepository repository;

  setUp(() => repository = MockAgentsRepository());

  test(
    'CreateAgent limpia el nombre y no envía una descripción vacía',
    () async {
      when(
        () => repository.createAgent(
          name: any(named: 'name'),
          description: any(named: 'description'),
        ),
      ).thenAnswer((_) async => detail());

      await CreateAgent(repository)(name: '  Tienda  ', description: '   ');

      verify(
        () => repository.createAgent(name: 'Tienda', description: null),
      ).called(1);
    },
  );

  test(
    'UpdateAgent convierte la descripción vacía en null (la borra, CA-8)',
    () async {
      when(
        () => repository.updateAgent(
          any(),
          name: any(named: 'name'),
          description: any(named: 'description'),
        ),
      ).thenAnswer((_) async => detail());

      await UpdateAgent(repository)('a1', name: ' Tienda ', description: '');

      verify(
        () => repository.updateAgent('a1', name: 'Tienda', description: null),
      ).called(1);
    },
  );

  test('AddSourceUrl limpia la URL', () async {
    when(
      () => repository.addUrl(any(), any()),
    ).thenAnswer((_) async => urlSource);
    await AddSourceUrl(repository)('a1', '  https://docs.ejemplo.com  ');
    verify(() => repository.addUrl('a1', 'https://docs.ejemplo.com')).called(1);
  });

  test(
    'los errores síncronos del repositorio llegan como error del Future',
    () async {
      when(
        () => repository.deleteAgent(any()),
      ).thenThrow(const Failure.notFound());
      final future = DeleteAgent(repository)('a1');
      await expectLater(future, throwsA(const Failure.notFound()));
    },
  );
}
