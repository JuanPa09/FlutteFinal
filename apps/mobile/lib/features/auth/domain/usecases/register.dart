import '../entities/registration_data.dart';
import '../entities/role.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

/// CA-3: crea la cuenta e inicia sesión automáticamente.
class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<User> call(RegistrationData data) async {
    return _repository.register(
      RegistrationData(
        fullName: data.fullName.trim(),
        email: AuthValidators.normalizeEmail(data.email),
        password: data.password,
        role: data.role,
        // El nombre del negocio solo aplica a administradores (CA-2).
        businessName: data.role == Role.admin
            ? data.businessName?.trim()
            : null,
      ),
    );
  }
}
