import '../entities/user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

/// CA-7. Lanza `Failure` si las credenciales no son válidas o la cuenta está bloqueada.
class Login {
  const Login(this._repository);

  final AuthRepository _repository;

  Future<User> call({required String email, required String password}) async {
    return _repository.login(
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
