import '../entities/role.dart';

/// Reglas de los formularios de autenticación (RN-1.1 a RN-1.4).
///
/// Son las mismas que valida el backend (`RegisterDto`). Cada función devuelve
/// el mensaje de error o `null` si el valor es válido, listo para `TextFormField.validator`.
abstract final class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _passwordPattern = RegExp(
    r'^(?=.*[A-Za-z])(?=.*\d).{8,}$',
  );

  /// RN-1.1: sin espacios alrededor y en minúsculas.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// RN-1.3
  static String? fullName(String? value) => _lengthBetween(
    value,
    empty: 'El nombre es obligatorio',
    outOfRange: 'El nombre debe tener entre 2 y 80 caracteres',
  );

  /// RN-1.1
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'El correo es obligatorio';
    if (email.length > 254 || !_emailPattern.hasMatch(email)) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  /// RN-1.2
  static String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'La contraseña es obligatoria';
    if (password.length > 128) return 'La contraseña es demasiado larga';
    if (!_passwordPattern.hasMatch(password)) {
      return 'La contraseña debe tener al menos 8 caracteres, una letra y un número';
    }
    return null;
  }

  /// RN-1.2: la confirmación debe coincidir.
  static String? passwordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirma tu contraseña';
    if (value != password) return 'Las contraseñas no coinciden';
    return null;
  }

  /// CA-2 / RN-1.4: obligatorio solo para administradores.
  static String? businessName(String? value, Role? role) {
    if (role != Role.admin) return null;
    return _lengthBetween(
      value,
      empty: 'El nombre del negocio es obligatorio',
      outOfRange: 'El nombre del negocio debe tener entre 2 y 80 caracteres',
    );
  }

  /// CA-1: el rol es obligatorio.
  static String? role(Role? value) =>
      value == null ? 'Elige si eres administrador o consumidor' : null;

  /// CA-8: en el login solo se exige que los campos no estén vacíos.
  /// Así no se revela nada sobre el formato esperado.
  static String? loginEmail(String? value) =>
      (value?.trim() ?? '').isEmpty ? 'El correo es obligatorio' : null;

  static String? loginPassword(String? value) =>
      (value ?? '').isEmpty ? 'La contraseña es obligatoria' : null;

  static String? _lengthBetween(
    String? value, {
    required String empty,
    required String outOfRange,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return empty;
    if (text.length < 2 || text.length > 80) return outOfRange;
    return null;
  }
}
