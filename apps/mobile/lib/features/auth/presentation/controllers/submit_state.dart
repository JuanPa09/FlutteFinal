import '../../../../core/errors/failure.dart';

/// Estado del envío de un formulario (login, registro).
sealed class SubmitState {
  const SubmitState();
}

final class SubmitIdle extends SubmitState {
  const SubmitIdle();
}

final class Submitting extends SubmitState {
  const Submitting();
}

final class SubmitFailed extends SubmitState {
  const SubmitFailed(this.failure);

  final Failure failure;
}
