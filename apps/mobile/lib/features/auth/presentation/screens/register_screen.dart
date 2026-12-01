import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/presentation/submit_state.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../../../core/widgets/password_field.dart';
import '../../domain/entities/registration_data.dart';
import '../../domain/entities/role.dart';
import '../../domain/validators/auth_validators.dart';
import '../controllers/register_controller.dart';
import '../widgets/role_selector.dart';

/// Registro con elección de rol (spec 001: CA-1 a CA-6, CA-16).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _businessName = TextEditingController();
  Role? _role;
  bool _submitted = false;

  /// Errores por campo devueltos por el servidor; se borran al editar el campo.
  Map<String, String> _serverErrors = const {};

  @override
  void dispose() {
    for (final controller in [
      _fullName,
      _email,
      _password,
      _confirmation,
      _businessName,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _serverErrors = const {};
    });
    if (!_formKey.currentState!.validate()) return; // CA-5
    FocusScope.of(context).unfocus();
    await ref
        .read(registerControllerProvider.notifier)
        .submit(
          RegistrationData(
            fullName: _fullName.text,
            email: _email.text,
            password: _password.text,
            role: _role!,
            businessName: _role == Role.admin ? _businessName.text : null,
          ),
        );
  }

  void _onSubmitStateChanged(SubmitState? _, SubmitState next) {
    if (next case SubmitFailed(:final failure)) {
      setState(() {
        _serverErrors = switch (failure) {
          EmailTakenFailure() => {'email': failureMessage(failure)}, // CA-4
          ValidationFailure(:final fieldErrors) => {
            for (final MapEntry(:key, :value) in fieldErrors.entries)
              if (value.isNotEmpty) key: value.first,
          },
          _ => const {},
        };
      });
    }
  }

  void _clearServerError(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() => _serverErrors = {..._serverErrors}..remove(field));
    }
  }

  void _goToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(registerControllerProvider, _onSubmitStateChanged);
    final submit = ref.watch(registerControllerProvider);
    final loading = submit is Submitting;

    // EmailTaken se muestra en el campo de correo; el resto, en el banner.
    final bannerMessage = switch (submit) {
      SubmitFailed(failure: EmailTakenFailure()) => null,
      SubmitFailed(:final failure) => failureMessage(failure),
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  autovalidateMode: _submitted
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (bannerMessage != null) ...[
                        MessageBanner(message: bannerMessage),
                        const SizedBox(height: 16),
                      ],
                      RoleSelector(
                        enabled: !loading,
                        onChanged: (role) => setState(() => _role = role),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _fullName,
                        enabled: !loading,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: AuthValidators.fullName,
                        forceErrorText: _serverErrors['fullName'],
                        onChanged: (_) => _clearServerError('fullName'),
                        decoration: const InputDecoration(
                          labelText: 'Nombre completo',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      // CA-2: solo para administradores.
                      if (_role == Role.admin) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _businessName,
                          enabled: !loading,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.organizationName],
                          validator: (value) =>
                              AuthValidators.businessName(value, _role),
                          forceErrorText: _serverErrors['businessName'],
                          onChanged: (_) => _clearServerError('businessName'),
                          decoration: const InputDecoration(
                            labelText: 'Nombre del negocio',
                            helperText:
                                'Lo verán los consumidores junto a tus agentes',
                            prefixIcon: Icon(Icons.storefront_outlined),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _email,
                        enabled: !loading,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        validator: AuthValidators.email,
                        forceErrorText: _serverErrors['email'],
                        onChanged: (_) => _clearServerError('email'),
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PasswordField(
                        controller: _password,
                        label: 'Contraseña',
                        enabled: !loading,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: AuthValidators.password,
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          'Mínimo 8 caracteres, con al menos una letra y un número',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(height: 16),
                      PasswordField(
                        controller: _confirmation,
                        label: 'Confirmar contraseña',
                        enabled: !loading,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (value) =>
                            AuthValidators.passwordConfirmation(
                              value,
                              _password.text,
                            ),
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 24),
                      LoadingButton(
                        label: 'Crear cuenta',
                        loading: loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: loading ? null : _goToLogin,
                        child: const Text('¿Ya tienes cuenta? Inicia sesión'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
