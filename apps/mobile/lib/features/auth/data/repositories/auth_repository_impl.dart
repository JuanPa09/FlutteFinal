import 'dart:convert';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/access_token_holder.dart';
import '../../../../core/storage/secure_session_storage.dart';
import '../../domain/entities/registration_data.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_response_dto.dart';
import '../models/user_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required SecureSessionStorage storage,
    required AccessTokenHolder accessToken,
  }) : _remote = remote,
       _storage = storage,
       _accessToken = accessToken;

  final AuthRemoteDataSource _remote;
  final SecureSessionStorage _storage;
  final AccessTokenHolder _accessToken;

  @override
  Future<User> register(RegistrationData data) async =>
      _startSession(await _remote.register(data));

  @override
  Future<User> login({required String email, required String password}) async =>
      _startSession(await _remote.login(email: email, password: password));

  @override
  Future<User> refreshSession() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null) throw const Failure.sessionExpired();
    try {
      return await _startSession(await _remote.refresh(refreshToken));
    } on SessionExpiredFailure {
      await clearLocalSession();
      rethrow;
    }
  }

  @override
  Future<bool> hasStoredSession() async =>
      await _storage.readRefreshToken() != null;

  @override
  Future<User?> cachedUser() async {
    final json = await _storage.readUserJson();
    if (json == null) return null;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return UserDto.fromJson(map).toDomain();
    } on Object {
      // Caché corrupta: se ignora y se pedirá iniciar sesión.
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      final refreshToken = await _storage.readRefreshToken();
      if (refreshToken != null) await _remote.logout(refreshToken);
    } on Failure {
      // CA-15: aunque el servidor no responda, el dispositivo queda limpio.
    } finally {
      await clearLocalSession();
    }
  }

  @override
  Future<void> clearLocalSession() async {
    _accessToken.clear();
    await _storage.clear();
  }

  Future<User> _startSession(AuthResponseDto response) async {
    final User user;
    try {
      user = response.user.toDomain();
    } on FormatException catch (e) {
      throw Failure.unknown(message: e.message);
    }
    _accessToken.token = response.accessToken;
    await _storage.save(
      refreshToken: response.refreshToken,
      userJson: jsonEncode(response.user.toJson()),
    );
    return user;
  }
}
