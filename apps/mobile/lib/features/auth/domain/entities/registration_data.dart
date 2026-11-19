import 'role.dart';

/// Datos del formulario de registro (CA-1, CA-2).
class RegistrationData {
  const RegistrationData({
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
    this.businessName,
  });

  final String fullName;
  final String email;
  final String password;
  final Role role;

  /// Solo se envía si [role] es administrador.
  final String? businessName;
}
