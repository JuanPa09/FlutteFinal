import 'dart:typed_data';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_config.dart';
import 'package:docagents/features/agents/domain/entities/publication.dart';
import 'package:docagents/features/agents/domain/entities/source.dart';
import 'package:docagents/features/agents/domain/usecases/agents_usecases.dart';
import 'package:docagents/features/agents/domain/validators/agent_config_validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agents_fixtures.dart';

void main() {
  group('AgentConfigValidators (RN-4.2, CA-5, CA-6)', () {
    test('acepta cada texto justo en su límite y rechaza uno más', () {
      expect(AgentConfigValidators.welcomeMessage('a' * 300), isNull);
      expect(
        AgentConfigValidators.welcomeMessage('a' * 301),
        AgentConfigValidators.welcomeTooLong,
      );
      expect(AgentConfigValidators.extraInstructions('a' * 1000), isNull);
      expect(
        AgentConfigValidators.extraInstructions('a' * 1001),
        AgentConfigValidators.instructionsTooLong,
      );
      expect(AgentConfigValidators.fallbackContact('a' * 200), isNull);
      expect(
        AgentConfigValidators.fallbackContact('a' * 201),
        AgentConfigValidators.contactTooLong,
      );
    });

    test('los espacios alrededor no cuentan para el límite', () {
      expect(AgentConfigValidators.welcomeMessage('  ${'a' * 300}  '), isNull);
    });

    test('los campos opcionales vacíos son válidos', () {
      expect(AgentConfigValidators.welcomeMessage(null), isNull);
      expect(AgentConfigValidators.extraInstructions(''), isNull);
    });

    test(
      'CA-5: una pregunta vacía o de más de 100 caracteres no es válida',
      () {
        expect(AgentConfigValidators.question('   '), isNotNull);
        expect(AgentConfigValidators.question('a' * 101), isNotNull);
        expect(AgentConfigValidators.question(' ${'a' * 100} '), isNull);
      },
    );

    test('CA-5: hasta 4 preguntas', () {
      expect(AgentConfigValidators.questions(['1', '2', '3', '4']), isNull);
      expect(
        AgentConfigValidators.questions(['1', '2', '3', '4', '5']),
        AgentConfigValidators.tooManyQuestions,
      );
    });

    test('CA-5: repetidas sin distinguir mayúsculas ni espacios', () {
      expect(
        AgentConfigValidators.questions(['¿Hacen envíos?', ' ¿HACEN ENVÍOS? ']),
        AgentConfigValidators.repeatedQuestion,
      );
      expect(
        AgentConfigValidators.isRepeated('¿hacen envíos?', ['¿Hacen envíos?']),
        isTrue,
      );
      expect(
        AgentConfigValidators.isRepeated('Otra', ['¿Hacen envíos?']),
        isFalse,
      );
    });

    test(
      'validate devuelve los errores por campo con las claves del servidor',
      () {
        final errors = AgentConfigValidators.validate(
          AgentConfigInput(
            welcomeMessage: 'a' * 301,
            suggestedQuestions: const ['x', 'X'],
          ),
        );
        expect(errors.keys, ['welcomeMessage', 'suggestedQuestions']);
        expect(
          AgentConfigValidators.validate(const AgentConfigInput()),
          isEmpty,
        );
      },
    );
  });

  group('entidades', () {
    test(
      'CA-2: la bienvenida efectiva usa la predeterminada si no hay otra',
      () {
        const config = AgentConfig(
          defaultWelcomeMessage: '¡Hola! Soy Tienda. ¿En qué te puedo ayudar?',
        );
        expect(config.effectiveWelcome, config.defaultWelcomeMessage);
        expect(
          config.copyWith(welcomeMessage: 'Bienvenido').effectiveWelcome,
          'Bienvenido',
        );
      },
    );

    test('toInput conserva lo editable', () {
      const config = AgentConfig(
        defaultWelcomeMessage: 'x',
        welcomeMessage: 'Hola',
        tone: AgentTone.concise,
        extraInstructions: 'Sé breve',
        suggestedQuestions: ['¿Precio?'],
        fallbackContact: '5555-1234',
      );
      expect(
        config.toInput(),
        const AgentConfigInput(
          welcomeMessage: 'Hola',
          tone: AgentTone.concise,
          extraInstructions: 'Sé breve',
          suggestedQuestions: ['¿Precio?'],
          fallbackContact: '5555-1234',
        ),
      );
    });

    test('Publication: lo que falta y los avisos', () {
      const publication = Publication(
        canPublish: false,
        requirements: [
          PublicationRequirement(key: RequirementKey.description, met: true),
          PublicationRequirement(
            key: RequirementKey.idle,
            met: false,
            reason: RequirementReason.processing,
          ),
        ],
        pendingMcpServers: 1,
      );
      expect(publication.missing.single.key, RequirementKey.idle);
      expect(publication.hasWarnings, isTrue);
      expect(Publication.empty.hasWarnings, isFalse);
    });

    test('CA-20: la última fuente Lista solo importa si está Publicado', () {
      final failed = urlSource.copyWith(status: SourceStatus.failed);
      final draft = detail(sources: [fileSource, failed]);
      final published = draft.copyWith(status: AgentStatus.published);

      expect(draft.isLastReadySource(fileSource), isFalse);
      expect(published.isLastReadySource(fileSource), isTrue);
      expect(published.isLastReadySource(failed), isFalse);
      expect(
        published
            .copyWith(sources: [fileSource, urlSource])
            .isLastReadySource(fileSource),
        isFalse,
      );
    });
  });

  group('casos de uso', () {
    late MockAgentsRepository repository;

    setUpAll(registerAgentsFallbacks);
    setUp(() => repository = MockAgentsRepository());

    test(
      'SaveAgentConfig recorta, convierte vacíos en null y conserva el orden',
      () async {
        when(
          () => repository.saveConfig(any(), any()),
        ).thenAnswer((_) async => detail());

        await SaveAgentConfig(repository)(
          'a1',
          const AgentConfigInput(
            welcomeMessage: '   ',
            tone: AgentTone.friendly,
            extraInstructions: '  Sé amable  ',
            suggestedQuestions: ['  ¿B?  ', '¿A?'],
            fallbackContact: '',
          ),
        );

        verify(
          () => repository.saveConfig(
            'a1',
            const AgentConfigInput(
              tone: AgentTone.friendly,
              extraInstructions: 'Sé amable',
              suggestedQuestions: ['¿B?', '¿A?'],
            ),
          ),
        ).called(1);
      },
    );

    test(
      'SaveAgentConfig no llama al servidor si algo es inválido (CA-6)',
      () async {
        await expectLater(
          SaveAgentConfig(repository)(
            'a1',
            const AgentConfigInput(suggestedQuestions: ['Hola', ' hola ']),
          ),
          throwsA(
            isA<ValidationFailure>().having(
              (f) => f.fieldErrors['suggestedQuestions'],
              'suggestedQuestions',
              [AgentConfigValidators.repeatedQuestion],
            ),
          ),
        );
        verifyNever(() => repository.saveConfig(any(), any()));
      },
    );

    test('UploadAgentAvatar rechaza más de 5 MB sin subir (CA-9)', () async {
      await expectLater(
        UploadAgentAvatar(repository)(
          'a1',
          Uint8List(AgentConfigLimits.maxAvatarBytes + 1),
          fileName: 'logo.jpg',
        ),
        throwsA(
          isA<RejectedFailure>()
              .having((f) => f.code, 'code', 'IMAGE_TOO_LARGE')
              .having((f) => f.details['maxMb'], 'maxMb', 5),
        ),
      );
      verifyNever(
        () => repository.uploadAvatar(
          any(),
          any(),
          fileName: any(named: 'fileName'),
        ),
      );
    });

    test('UploadAgentAvatar sube hasta 5 MB y devuelve la versión', () async {
      when(
        () => repository.uploadAvatar(
          any(),
          any(),
          fileName: any(named: 'fileName'),
        ),
      ).thenAnswer((_) async => 'v1');
      expect(
        await UploadAgentAvatar(repository)(
          'a1',
          Uint8List(AgentConfigLimits.maxAvatarBytes),
          fileName: 'logo.jpg',
        ),
        'v1',
      );
    });

    test('publicar, despublicar e imagen delegan al repositorio', () async {
      when(() => repository.publish('a1')).thenAnswer((_) async => detail());
      when(() => repository.unpublish('a1')).thenAnswer((_) async => detail());
      when(() => repository.deleteAvatar('a1')).thenAnswer((_) async {});
      when(
        () => repository.getAvatar('a1'),
      ).thenAnswer((_) async => Uint8List.fromList([1, 2]));

      await PublishAgent(repository)('a1');
      await UnpublishAgent(repository)('a1');
      await RemoveAgentAvatar(repository)('a1');
      expect(await GetAgentAvatar(repository)('a1'), [1, 2]);

      verify(() => repository.publish('a1')).called(1);
      verify(() => repository.unpublish('a1')).called(1);
      verify(() => repository.deleteAvatar('a1')).called(1);
    });

    test('un error síncrono del repositorio llega como error del Future', () {
      when(() => repository.publish(any())).thenThrow(const Failure.network());
      expect(PublishAgent(repository)('a1'), throwsA(isA<NetworkFailure>()));
    });
  });
}
