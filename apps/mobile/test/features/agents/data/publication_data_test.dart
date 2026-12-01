import 'dart:convert';
import 'dart:typed_data';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/datasources/agents_remote_data_source.dart';
import 'package:docagents/features/agents/data/repositories/agents_repository_impl.dart';
import 'package:docagents/features/agents/domain/entities/agent.dart';
import 'package:docagents/features/agents/domain/entities/agent_config.dart';
import 'package:docagents/features/agents/domain/entities/publication.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';
import 'agents_fixtures.dart';

const configJson = {
  'welcomeMessage': null,
  'defaultWelcomeMessage':
      '¡Hola! Soy Tienda Natural. ¿En qué te puedo ayudar?',
  'tone': 'FRIENDLY',
  'extraInstructions': 'Recomienda el jabón de avena',
  'suggestedQuestions': ['¿Hacen envíos?', '¿Qué me recomiendas?'],
  'fallbackContact': 'WhatsApp 5555-1234',
};

const publicationJson = {
  'canPublish': false,
  'requirements': [
    {'key': 'DESCRIPTION', 'met': true, 'reason': null},
    {'key': 'KNOWLEDGE', 'met': true, 'reason': null},
    {'key': 'IDLE', 'met': false, 'reason': 'PROCESSING'},
    {'key': 'CURRENCY', 'met': false, 'reason': 'CURRENCY_MISSING'},
  ],
  'warnings': {'failedSources': 1, 'pendingMcpServers': 2},
  'publishedAt': null,
  'attention': <String>[],
};

final publishedDetailJson = {
  ...agentDetailWithAnalysisJson,
  'status': 'PUBLISHED',
  'avatarVersion': 'abc123def4567890',
  'attention': ['NO_READY_SOURCES'],
  'config': configJson,
  'publication': {
    ...publicationJson,
    'canPublish': true,
    'publishedAt': '2026-12-01T15:00:00.000Z',
    'attention': ['NO_READY_SOURCES'],
  },
};

void main() {
  late FakeHttpAdapter adapter;
  late AgentsRepositoryImpl repository;

  setUp(() {
    adapter = FakeHttpAdapter(
      (_) async => FakeResponse(200, publishedDetailJson),
    );
    repository = AgentsRepositoryImpl(AgentsRemoteDataSource(fakeDio(adapter)));
  });

  group('detalle y lista (spec 004)', () {
    test('convierte la configuración, la publicación y la atención', () async {
      final agent = await repository.getAgent('a1');

      expect(agent.status, AgentStatus.published);
      expect(agent.isPublished, isTrue);
      expect(agent.avatarVersion, 'abc123def4567890');
      expect(agent.attention, [AttentionReason.noReadySources]);
      expect(agent.needsAttention, isTrue);

      expect(agent.config.tone, AgentTone.friendly);
      expect(agent.config.welcomeMessage, isNull);
      expect(agent.config.effectiveWelcome, startsWith('¡Hola! Soy Tienda'));
      expect(agent.config.suggestedQuestions, hasLength(2));
      expect(agent.config.extraInstructions, 'Recomienda el jabón de avena');

      final publication = agent.publication;
      expect(publication.canPublish, isTrue);
      expect(publication.publishedAt, DateTime.utc(2026, 12, 1, 15));
      expect(publication.failedSources, 1);
      expect(publication.pendingMcpServers, 2);
      expect(publication.missing.map((r) => (r.key, r.reason)), [
        (RequirementKey.idle, RequirementReason.processing),
        (RequirementKey.currency, RequirementReason.currencyMissing),
      ]);
    });

    test(
      'sin los campos nuevos (respuesta antigua) usa los valores vacíos',
      () async {
        adapter.handler = (_) async => const FakeResponse(200, agentDetailJson);
        final agent = await repository.getAgent('a1');
        expect(agent.config, AgentConfig.empty);
        expect(agent.publication, Publication.empty);
        expect(agent.avatarVersion, isNull);
        expect(agent.attention, isEmpty);
      },
    );

    test(
      'un requisito o motivo nuevo del servidor no rompe la app (genérico)',
      () async {
        adapter.handler = (_) async => FakeResponse(200, {
          ...publishedDetailJson,
          'attention': ['QUOTA_EXCEEDED'],
          'publication': {
            ...publicationJson,
            'requirements': [
              {'key': 'TERMS', 'met': false, 'reason': 'TERMS_NOT_ACCEPTED'},
            ],
          },
        });
        final agent = await repository.getAgent('a1');
        expect(agent.attention, [AttentionReason.unknown]);
        expect(
          agent.publication.requirements.single,
          const PublicationRequirement(
            key: RequirementKey.unknown,
            met: false,
            reason: RequirementReason.unknown,
          ),
        );
      },
    );

    test('un tono desconocido → UnknownFailure', () async {
      adapter.handler = (_) async => FakeResponse(200, {
        ...publishedDetailJson,
        'config': {...configJson, 'tone': 'GRACIOSO'},
      });
      await expectLater(
        repository.getAgent('a1'),
        throwsA(isA<UnknownFailure>()),
      );
    });

    test('la lista trae la imagen y la atención', () async {
      // Mapa no constante: sobrescribe claves del spread.
      final published = Map<String, Object?>.of(agentSummaryJson)
        ..addAll({
          'status': 'PUBLISHED',
          'avatarVersion': 'v1',
          'attention': ['CURRENCY_MISSING'],
        });
      adapter.handler = (_) async => FakeResponse(200, [published]);
      final [agent] = await repository.listAgents();
      expect(agent.avatarVersion, 'v1');
      expect(agent.attention, [AttentionReason.currencyMissing]);
      expect(agent.needsAttention, isTrue);
    });
  });

  group('configuración (CA-1 a CA-7)', () {
    test('PUT /config con todos los campos, también los vacíos', () async {
      await repository.saveConfig(
        'a1',
        const AgentConfigInput(
          tone: AgentTone.concise,
          suggestedQuestions: ['¿Hacen envíos?'],
        ),
      );

      final request = adapter.requests.single;
      expect('${request.method} ${request.path}', 'PUT /agents/a1/config');
      expect(request.data, {
        'welcomeMessage': null,
        'tone': 'CONCISE',
        'extraInstructions': null,
        'suggestedQuestions': ['¿Hacen envíos?'],
        'fallbackContact': null,
      });
    });

    test(
      'los errores por campo del servidor → ValidationFailure (CA-6)',
      () async {
        adapter.handler = (_) async => FakeResponse(
          400,
          errorBody('VALIDATION_ERROR', {
            'fields': {
              'welcomeMessage': [
                'El mensaje de bienvenida puede tener hasta 300 caracteres',
              ],
            },
          }),
        );
        await expectLater(
          repository.saveConfig('a1', const AgentConfigInput()),
          throwsA(
            isA<ValidationFailure>().having(
              (f) => f.fieldErrors.keys,
              'campos',
              ['welcomeMessage'],
            ),
          ),
        );
      },
    );
  });

  group('imagen (CA-8 a CA-10)', () {
    test('sube con el campo image y devuelve la versión', () async {
      adapter.handler = (_) async =>
          const FakeResponse(200, {'avatarVersion': 'v2'});

      final version = await repository.uploadAvatar(
        'a1',
        Uint8List.fromList([0xff, 0xd8, 0xff, 1, 2, 3]),
        fileName: 'logo.jpg',
      );

      expect(version, 'v2');
      final request = adapter.requests.single;
      expect('${request.method} ${request.path}', 'PUT /agents/a1/avatar');
      final body = latin1.decode(adapter.bodies.single);
      expect(body, contains('name="image"; filename="logo.jpg"'));
    });

    test('un rechazo del servidor llega como RejectedFailure', () async {
      adapter.handler = (_) async =>
          FakeResponse(415, errorBody('UNSUPPORTED_IMAGE_TYPE'));
      await expectLater(
        repository.uploadAvatar('a1', Uint8List(4), fileName: 'x.gif'),
        throwsA(
          isA<RejectedFailure>().having(
            (f) => f.code,
            'code',
            'UNSUPPORTED_IMAGE_TYPE',
          ),
        ),
      );
    });

    test('descarga los bytes de la imagen', () async {
      final webp = Uint8List.fromList(utf8.encode('RIFF....WEBP'));
      adapter.handler = (_) async => FakeResponse.bytes(200, webp);

      expect(await repository.getAvatar('a1'), webp);
      expect(adapter.requests.single.path, '/agents/a1/avatar');
    });

    test('sin imagen → NotFoundFailure', () async {
      adapter.handler = (_) async => FakeResponse(404, errorBody('NOT_FOUND'));
      await expectLater(
        repository.getAvatar('a1'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('quitar la imagen', () async {
      adapter.handler = (_) async => const FakeResponse(204);
      await repository.deleteAvatar('a1');
      final request = adapter.requests.single;
      expect('${request.method} ${request.path}', 'DELETE /agents/a1/avatar');
    });
  });

  group('publicar y despublicar (CA-14, CA-16, CA-17)', () {
    test('POST /publish y /unpublish devuelven el detalle', () async {
      final published = await repository.publish('a1');
      expect(published.status, AgentStatus.published);
      await repository.unpublish('a1');

      expect(adapter.requests.map((r) => '${r.method} ${r.path}'), [
        'POST /agents/a1/publish',
        'POST /agents/a1/unpublish',
      ]);
    });

    test('si falta algo → RejectedFailure con los requisitos', () async {
      adapter.handler = (_) async => FakeResponse(
        409,
        errorBody('AGENT_NOT_PUBLISHABLE', {
          'requirements': [
            {'key': 'IDLE', 'met': false, 'reason': 'PROCESSING'},
          ],
        }),
      );
      await expectLater(
        repository.publish('a1'),
        throwsA(
          isA<RejectedFailure>().having(
            (f) => f.code,
            'code',
            'AGENT_NOT_PUBLISHABLE',
          ),
        ),
      );
    });
  });
}
