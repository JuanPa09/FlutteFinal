import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../data/auth_data_providers.dart';
import '../../domain/entities/registration_data.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/restore_session.dart';
import '../providers/auth_usecase_providers.dart';
import 'session_state.dart';

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Fuente de verdad de la sesión en la app.
///
/// - Al crearse, restaura la sesión guardada (CA-11).
/// - Escucha `SessionEvents.onExpired` del interceptor HTTP (CA-12).
/// - `login` y `register` propagan el `Failure` para que cada pantalla lo muestre.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    final subscription = ref
        .watch(sessionEventsProvider)
        .onExpired
        .listen((_) => unawaited(expire()));
    ref.onDispose(subscription.cancel);

    unawaited(Future.microtask(_restore));
    return const SessionUnknown();
  }

  Future<void> _restore() async {
    final result = await ref.read(restoreSessionProvider)();
    if (!ref.mounted) return;
    state = switch (result) {
      RestoredUser(:final user) => Authenticated(user),
      NoSession() => const Unauthenticated(),
      ExpiredSession() => const Unauthenticated(
        reason: UnauthenticatedReason.sessionExpired,
      ),
    };
  }

  /// CA-7. Lanza `Failure` si no se puede iniciar sesión.
  Future<User> login({required String email, required String password}) async {
    final user = await ref.read(loginProvider)(
      email: email,
      password: password,
    );
    if (ref.mounted) state = Authenticated(user);
    return user;
  }

  /// CA-3. Lanza `Failure` si no se puede registrar.
  Future<User> register(RegistrationData data) async {
    final user = await ref.read(registerProvider)(data);
    if (ref.mounted) state = Authenticated(user);
    return user;
  }

  /// CA-15
  Future<void> logout() async {
    await ref.read(logoutProvider)();
    if (ref.mounted) state = const Unauthenticated();
  }

  /// CA-12: la sesión dejó de ser válida mientras se usaba la app.
  Future<void> expire() async {
    if (state is! Authenticated) return;
    await ref.read(authRepositoryProvider).clearLocalSession();
    if (ref.mounted) {
      state = const Unauthenticated(
        reason: UnauthenticatedReason.sessionExpired,
      );
    }
  }
}
