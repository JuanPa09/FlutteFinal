import 'package:docagents/features/auth/domain/entities/registration_data.dart';
import 'package:docagents/features/auth/domain/entities/role.dart';
import 'package:docagents/features/auth/domain/entities/user.dart';
import 'package:docagents/features/auth/domain/repositories/auth_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const consumerUser = User(
  id: 'u1',
  email: 'ana@ejemplo.com',
  fullName: 'Ana Pérez',
  role: Role.consumer,
);

const adminUser = User(
  id: 'u2',
  email: 'carlos@tienda.com',
  fullName: 'Carlos Ruiz',
  role: Role.admin,
  businessName: 'Tienda Natural',
);

const consumerRegistration = RegistrationData(
  fullName: 'Ana Pérez',
  email: 'ana@ejemplo.com',
  password: 'Secreta123',
  role: Role.consumer,
);

void registerAuthFallbacks() {
  registerFallbackValue(consumerRegistration);
}
