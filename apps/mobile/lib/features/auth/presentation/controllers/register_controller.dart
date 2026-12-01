import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/submit_state.dart';
import '../../domain/entities/registration_data.dart';
import 'session_controller.dart';

final registerControllerProvider =
    NotifierProvider.autoDispose<RegisterController, SubmitState>(
      RegisterController.new,
    );

/// Envío del formulario de registro. Si sale bien, la sesión queda iniciada
/// y el router lleva al home del rol (CA-3).
class RegisterController extends Notifier<SubmitState> {
  @override
  SubmitState build() => const SubmitIdle();

  Future<void> submit(RegistrationData data) async {
    if (state is Submitting) return; // CA-6: sin envíos duplicados
    state = const Submitting();
    try {
      await ref.read(sessionControllerProvider.notifier).register(data);
      if (ref.mounted) state = const SubmitIdle();
    } on Failure catch (failure) {
      if (ref.mounted) state = SubmitFailed(failure);
    }
  }
}
