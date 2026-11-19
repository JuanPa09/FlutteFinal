import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/role.dart';
import '../../domain/entities/user.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

/// Usuario tal como lo envía la API (`PublicUser` en el backend).
@freezed
abstract class UserDto with _$UserDto {
  const factory UserDto({
    required String id,
    required String email,
    required String fullName,

    /// `ADMIN` | `CONSUMER`
    required String role,
    String? businessName,
  }) = _UserDto;

  const UserDto._();

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);

  factory UserDto.fromDomain(User user) => UserDto(
    id: user.id,
    email: user.email,
    fullName: user.fullName,
    role: roleToApi(user.role),
    businessName: user.businessName,
  );

  /// Lanza [FormatException] si el rol no es reconocido.
  User toDomain() => User(
    id: id,
    email: email,
    fullName: fullName,
    role: roleFromApi(role),
    businessName: businessName,
  );
}

String roleToApi(Role role) => switch (role) {
  Role.admin => 'ADMIN',
  Role.consumer => 'CONSUMER',
};

Role roleFromApi(String value) => switch (value) {
  'ADMIN' => Role.admin,
  'CONSUMER' => Role.consumer,
  _ => throw FormatException('Rol desconocido: $value'),
};
