import 'package:docagents/core/router/app_routes.dart';
import 'package:docagents/core/router/redirect.dart';
import 'package:docagents/features/auth/presentation/controllers/session_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/auth_fixtures.dart';

void main() {
  const admin = Authenticated(adminUser);
  const consumer = Authenticated(consumerUser);
  const anonymous = Unauthenticated();
  const unknown = SessionUnknown();

  // (sesión, ruta pedida, destino esperado; null = se queda)
  final cases = <(String, SessionState, String, String?)>[
    ('restaurando → splash', unknown, AppRoutes.login, AppRoutes.splash),
    ('restaurando en splash se queda', unknown, AppRoutes.splash, null),
    (
      'sin sesión en splash → login',
      anonymous,
      AppRoutes.splash,
      AppRoutes.login,
    ),
    ('sin sesión puede ver login', anonymous, AppRoutes.login, null),
    ('sin sesión puede ver registro', anonymous, AppRoutes.register, null),
    (
      'sin sesión no entra a admin',
      anonymous,
      AppRoutes.admin,
      AppRoutes.login,
    ),
    (
      'sin sesión no entra a consumer',
      anonymous,
      AppRoutes.consumer,
      AppRoutes.login,
    ),
    (
      'CA-13: admin desde splash → admin',
      admin,
      AppRoutes.splash,
      AppRoutes.admin,
    ),
    (
      'CA-13: admin desde login → admin',
      admin,
      AppRoutes.login,
      AppRoutes.admin,
    ),
    (
      'CA-13: consumer desde login → consumer',
      consumer,
      AppRoutes.login,
      AppRoutes.consumer,
    ),
    ('admin se queda en su área', admin, AppRoutes.admin, null),
    ('admin en subruta de su área', admin, '${AppRoutes.admin}/agentes', null),
    (
      'CA-14: consumer no entra a admin',
      consumer,
      AppRoutes.admin,
      AppRoutes.consumer,
    ),
    (
      'CA-14: admin no entra a consumer',
      admin,
      AppRoutes.consumer,
      AppRoutes.admin,
    ),
    (
      'CA-14: prefijo engañoso no cuela',
      consumer,
      '/administrador',
      AppRoutes.consumer,
    ),
    (
      'con sesión no vuelve al registro',
      consumer,
      AppRoutes.register,
      AppRoutes.consumer,
    ),
  ];

  for (final (description, session, location, expected) in cases) {
    test(
      description,
      () => expect(resolveRedirect(session, location), expected),
    );
  }
}
