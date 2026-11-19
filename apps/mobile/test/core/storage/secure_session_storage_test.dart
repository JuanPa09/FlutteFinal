import 'package:docagents/core/storage/secure_session_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('guarda, lee y limpia la sesión', () async {
    final storage = SecureSessionStorage();
    expect(await storage.readRefreshToken(), isNull);

    await storage.save(refreshToken: 'r1', userJson: '{"id":"u1"}');
    expect(await storage.readRefreshToken(), 'r1');
    expect(await storage.readUserJson(), '{"id":"u1"}');

    await storage.clear();
    expect(await storage.readRefreshToken(), isNull);
    expect(await storage.readUserJson(), isNull);
  });
}
