import 'package:docagents/features/auth/domain/entities/role.dart';
import 'package:docagents/features/auth/domain/entities/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const admin = User(
    id: '1',
    email: 'carlos@tienda.com',
    fullName: 'Carlos',
    role: Role.admin,
    businessName: 'Tienda Natural',
  );

  test('dos usuarios con los mismos datos son iguales', () {
    expect(admin, admin.copyWith());
    expect(admin == admin.copyWith(fullName: 'Otro'), isFalse);
  });

  test('isAdmin depende del rol', () {
    expect(admin.isAdmin, isTrue);
    expect(admin.copyWith(role: Role.consumer).isAdmin, isFalse);
  });
}
