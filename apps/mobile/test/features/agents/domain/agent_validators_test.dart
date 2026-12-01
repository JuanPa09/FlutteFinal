import 'package:docagents/features/agents/domain/validators/agent_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('name (CA-5, RN-2.3)', () {
    test('acepta 3 a 60 caracteres sin contar espacios externos', () {
      expect(AgentValidators.name('  Abc  '), isNull);
      expect(AgentValidators.name('x' * 60), isNull);
    });

    test('exige el nombre', () {
      expect(AgentValidators.name('   '), 'El nombre es obligatorio');
      expect(AgentValidators.name(null), 'El nombre es obligatorio');
    });

    test('rechaza longitudes fuera de rango', () {
      const message = 'El nombre debe tener entre 3 y 60 caracteres';
      expect(AgentValidators.name('Ab'), message);
      expect(AgentValidators.name('x' * 61), message);
    });
  });

  group('description (RN-2.3)', () {
    test('es opcional y admite hasta 300 caracteres', () {
      expect(AgentValidators.description(null), isNull);
      expect(AgentValidators.description(''), isNull);
      expect(AgentValidators.description('x' * 300), isNull);
      expect(
        AgentValidators.description('x' * 301),
        'La descripción puede tener hasta 300 caracteres',
      );
    });
  });

  group('url', () {
    test('acepta URLs http/https públicas', () {
      for (final url in [
        'https://docs.ejemplo.com/guia',
        '  http://ejemplo.com  ',
        'https://ejemplo.com:8443/a?b=1#c',
        'https://8.8.8.8/',
      ]) {
        expect(AgentValidators.url(url), isNull, reason: url);
      }
    });

    test('CA-16: rechaza formatos inválidos', () {
      for (final url in [
        '',
        'ejemplo.com',
        'ftp://ejemplo.com',
        'https://',
        'no es url',
        'https://${'a' * 2050}.com',
      ]) {
        expect(
          AgentValidators.url(url),
          AgentValidators.invalidUrlMessage,
          reason: url,
        );
      }
    });

    test('CA-17: rechaza direcciones locales o internas', () {
      for (final url in [
        'http://localhost:3000',
        'http://app.localhost',
        'http://impresora.local',
        'http://intranet/wiki',
        'http://127.0.0.1',
        'http://10.0.0.5',
        'http://172.20.1.1',
        'http://192.168.1.1',
        'http://169.254.169.254/latest',
        'http://100.64.0.1',
        'http://[::1]/',
        'http://[fd00::1]/',
        'https://usuario:clave@ejemplo.com',
      ]) {
        expect(
          AgentValidators.url(url),
          AgentValidators.urlNotAllowedMessage,
          reason: url,
        );
      }
    });
  });
}
