import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persistencia de la sesión en Keychain (iOS) / Keystore (Android).
///
/// Guarda el refresh token y una copia del usuario (JSON) para arrancar sin conexión.
/// El access token nunca se guarda en disco.
class SecureSessionStorage {
  SecureSessionStorage([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // No se sincroniza con iCloud ni se migra a otro dispositivo.
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const _refreshTokenKey = 'session.refresh_token';
  static const _userKey = 'session.user';

  final FlutterSecureStorage _storage;

  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<String?> readUserJson() => _storage.read(key: _userKey);

  Future<void> save({
    required String refreshToken,
    required String userJson,
  }) async {
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(key: _userKey, value: userJson);
  }

  Future<void> clear() async {
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userKey);
  }
}
