import '../repositories/auth_repository.dart';

/// CA-15: invalida la sesión y limpia el dispositivo, aun sin conexión.
class Logout {
  const Logout(this._repository);

  final AuthRepository _repository;

  Future<void> call() async => _repository.logout();
}
