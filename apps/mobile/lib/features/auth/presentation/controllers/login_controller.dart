import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/submit_state.dart';
import 'session_controller.dart';

final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, SubmitState>(
      LoginController.new,
    );

/// Envío del formulario de login. Si sale bien, el router lleva al home del rol.
class LoginController extends Notifier<SubmitState> {
  @override
  SubmitState build() => const SubmitIdle();

  Future<void> submit({required String email, required String password}) async {
    if (state is Submitting) return; // CA-10: sin envíos duplicados
    state = const Submitting();
    try {
      await ref
          .read(sessionControllerProvider.notifier)
          .login(email: email, password: password);
      if (ref.mounted) state = const SubmitIdle();
    } on Failure catch (failure) {
      if (ref.mounted) state = SubmitFailed(failure);
    }
  }
}
