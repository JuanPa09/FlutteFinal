import 'package:dio/dio.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_error_mapper.dart';
import '../../../../core/network/request_flags.dart';
import '../../domain/entities/registration_data.dart';
import '../../domain/entities/role.dart';
import '../models/auth_response_dto.dart';
import '../models/user_dto.dart';

/// Llamadas HTTP a `/auth/*`. Convierte todos los errores en [Failure].
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthResponseDto> register(RegistrationData data) {
    return _authRequest('/auth/register', {
      'fullName': data.fullName.trim(),
      'email': data.email.trim().toLowerCase(),
      'password': data.password,
      'role': roleToApi(data.role),
      if (data.role == Role.admin) 'businessName': data.businessName?.trim(),
    });
  }

  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) {
    return _authRequest('/auth/login', {
      'email': email.trim().toLowerCase(),
      'password': password,
    });
  }

  Future<AuthResponseDto> refresh(String refreshToken) {
    return _authRequest('/auth/refresh', {'refreshToken': refreshToken});
  }

  /// Requiere sesión: el `AuthInterceptor` agrega el access token.
  Future<void> logout(String refreshToken) => _guard(
    () => _dio.post<void>('/auth/logout', data: {'refreshToken': refreshToken}),
  );

  Future<AuthResponseDto> _authRequest(
    String path,
    Map<String, Object?> body,
  ) async {
    final response = await _guard(
      () => _dio.post<Map<String, dynamic>>(
        path,
        data: body,
        options: Options(extra: RequestFlags.public),
      ),
    );
    final json = response.data;
    if (json == null) {
      throw const Failure.unknown(message: 'Respuesta vacía del servidor');
    }
    try {
      return AuthResponseDto.fromJson(json);
    } on Object catch (e) {
      throw Failure.unknown(message: 'Respuesta inválida: $e');
    }
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }
}
