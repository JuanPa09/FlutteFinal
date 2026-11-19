import 'package:freezed_annotation/freezed_annotation.dart';

import 'role.dart';

part 'user.freezed.dart';

/// Usuario autenticado. Nunca contiene la contraseña ni los tokens.
@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String fullName,
    required Role role,

    /// Solo los administradores tienen nombre de negocio (CA-2).
    String? businessName,
  }) = _User;

  const User._();

  bool get isAdmin => role == Role.admin;
}
