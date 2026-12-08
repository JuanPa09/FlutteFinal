import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/chat/domain/entities/chat_entities.dart';
import 'package:docagents/features/chat/domain/repositories/chat_repository.dart';
import 'package:docagents/features/chat/domain/usecases/chat_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements ChatRepository {}

void main() {
  late _MockRepo repository;

  setUpAll(() => registerFallbackValue(<ChatTurn>[]));
  setUp(() => repository = _MockRepo());

  test('normalizeMessage (CA-6): recorta; vacío o de más de 2.000 → null', () {
    expect(normalizeMessage('  hola  '), 'hola');
    expect(normalizeMessage('   '), isNull);
    expect(normalizeMessage('a' * 2000), hasLength(2000));
    expect(normalizeMessage('a' * 2001), isNull);
  });

  test('SendChatMessage envía el texto recortado', () async {
    when(
      () => repository.sendMessage(
        any(),
        clientMessageId: any(named: 'clientMessageId'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    await SendChatMessage(repository)(
      'a1',
      clientMessageId: 'c1',
      text: ' hola ',
    ).drain<void>();
    verify(
      () => repository.sendMessage('a1', clientMessageId: 'c1', text: 'hola'),
    ).called(1);
  });

  test(
    'SendChatMessage con texto inválido falla sin llamar al servidor',
    () async {
      await expectLater(
        SendChatMessage(repository)('a1', clientMessageId: 'c1', text: '  '),
        emitsError(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repository);
    },
  );

  test(
    'SendTestMessage (CA-25): agrega el mensaje y omite respuestas vacías',
    () async {
      when(
        () => repository.testChat(any(), any()),
      ).thenAnswer((_) => const Stream.empty());
      await SendTestMessage(repository)('a1', const [
        ChatTurn(role: ChatRole.user, text: 'hola'),
        ChatTurn(role: ChatRole.assistant, text: ''),
      ], ' ¿y? ').drain<void>();
      verify(
        () => repository.testChat('a1', const [
          ChatTurn(role: ChatRole.user, text: 'hola'),
          ChatTurn(role: ChatRole.user, text: '¿y?'),
        ]),
      ).called(1);
    },
  );
}
