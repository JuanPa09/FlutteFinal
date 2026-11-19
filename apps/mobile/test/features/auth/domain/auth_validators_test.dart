import 'package:docagents/features/auth/domain/entities/role.dart';
import 'package:docagents/features/auth/domain/validators/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeEmail (RN-1.1)', () {
    test('quita espacios y pasa a minúsculas', () {
      expect(
        AuthValidators.normalizeEmail('  Ana@Ejemplo.COM '),
        'ana@ejemplo.com',
      );
    });
  });

  group('fullName (RN-1.3)', () {
    test('acepta entre 2 y 80 caracteres', () {
      expect(AuthValidators.fullName('Ana'), isNull);
      expect(AuthValidators.fullName('a' * 80), isNull);
    });

    test('exige el campo', () {
      expect(AuthValidators.fullName(''), 'El nombre es obligatorio');
      expect(AuthValidators.fullName('   '), 'El nombre es obligatorio');
      expect(AuthValidators.fullName(null), 'El nombre es obligatorio');
    });

    test(
      'rechaza longitudes fuera de rango (cuenta sin espacios externos)',
      () {
        const message = 'El nombre debe tener entre 2 y 80 caracteres';
        expect(AuthValidators.fullName(' A '), message);
        expect(AuthValidators.fullName('a' * 81), message);
      },
    );
  });

  group('email (RN-1.1)', () {
    test('acepta correos válidos, incluso con espacios alrededor', () {
      expect(AuthValidators.email('ana@ejemplo.com'), isNull);
      expect(AuthValidators.email('  ANA@ejemplo.com '), isNull);
    });

    test('exige el campo', () {
      expect(AuthValidators.email(''), 'El correo es obligatorio');
    });

    test('rechaza formatos inválidos', () {
      for (final value in [
        'ana',
        'ana@',
        'ana@ejemplo',
        'a na@x.com',
        '@x.com',
      ]) {
        expect(
          AuthValidators.email(value),
          'Ingresa un correo válido',
          reason: value,
        );
      }
    });
  });

  group('password (RN-1.2)', () {
    test('acepta 8+ caracteres con letra y número', () {
      expect(AuthValidators.password('Secreta123'), isNull);
      expect(AuthValidators.password('abcdefg1'), isNull);
    });

    test('exige el campo', () {
      expect(AuthValidators.password(''), 'La contraseña es obligatoria');
    });

    test('rechaza contraseñas débiles', () {
      const message =
          'La contraseña debe tener al menos 8 caracteres, una letra y un número';
      expect(AuthValidators.password('Ab1'), message);
      expect(AuthValidators.password('SoloLetras'), message);
      expect(AuthValidators.password('12345678'), message);
    });

    test('rechaza más de 128 caracteres', () {
      expect(
        AuthValidators.password('a1${'x' * 127}'),
        'La contraseña es demasiado larga',
      );
    });
  });

  group('passwordConfirmation (RN-1.2)', () {
    test('exige que coincida', () {
      expect(
        AuthValidators.passwordConfirmation('Secreta123', 'Secreta123'),
        isNull,
      );
      expect(
        AuthValidators.passwordConfirmation('Secreta124', 'Secreta123'),
        'Las contraseñas no coinciden',
      );
      expect(
        AuthValidators.passwordConfirmation('', 'Secreta123'),
        'Confirma tu contraseña',
      );
    });
  });

  group('businessName (CA-2, RN-1.4)', () {
    test('es obligatorio solo para administradores', () {
      expect(AuthValidators.businessName('', Role.consumer), isNull);
      expect(AuthValidators.businessName(null, null), isNull);
      expect(
        AuthValidators.businessName('', Role.admin),
        'El nombre del negocio es obligatorio',
      );
      expect(AuthValidators.businessName('Tienda Natural', Role.admin), isNull);
    });

    test('valida la longitud para administradores', () {
      expect(
        AuthValidators.businessName('T', Role.admin),
        'El nombre del negocio debe tener entre 2 y 80 caracteres',
      );
    });
  });

  group('role (CA-1)', () {
    test('es obligatorio', () {
      expect(
        AuthValidators.role(null),
        'Elige si eres administrador o consumidor',
      );
      expect(AuthValidators.role(Role.admin), isNull);
    });
  });

  group('login (CA-8)', () {
    test('solo exige que los campos no estén vacíos', () {
      expect(AuthValidators.loginEmail('no-es-correo'), isNull);
      expect(AuthValidators.loginPassword('x'), isNull);
      expect(AuthValidators.loginEmail('  '), 'El correo es obligatorio');
      expect(AuthValidators.loginPassword(''), 'La contraseña es obligatoria');
    });
  });
}
