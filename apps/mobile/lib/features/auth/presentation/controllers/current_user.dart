import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user.dart';
import 'session_controller.dart';
import 'session_state.dart';

/// Usuario autenticado, o `null` si no hay sesión.
final currentUserProvider = Provider<User?>((ref) {
  return switch (ref.watch(sessionControllerProvider)) {
    Authenticated(:final user) => user,
    _ => null,
  };
});
