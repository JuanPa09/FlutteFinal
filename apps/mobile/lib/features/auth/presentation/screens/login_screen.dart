import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/presentation/submit_state.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../../../core/widgets/password_field.dart';
import '../../domain/validators/auth_validators.dart';
import '../controllers/login_controller.dart';
import '../controllers/session_controller.dart';
import '../controllers/session_state.dart';

/// Inicio de sesión (spec 001: CA-7 a CA-10, CA-12, CA-16).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  // Los controllers viven en el State: el texto se conserva tras un error (CA-16).
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(loginControllerProvider.notifier)
        .submit(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final submit = ref.watch(loginControllerProvider);
    final session = ref.watch(sessionControllerProvider);
    final loading = submit is Submitting;
    final theme = Theme.of(context);

    final String? bannerMessage;
    final MessageBannerKind bannerKind;
    if (submit case SubmitFailed(:final failure)) {
      bannerMessage = failureMessage(failure);
      bannerKind = MessageBannerKind.error;
    } else if (session case Unauthenticated(
      reason: UnauthenticatedReason.sessionExpired,
    )) {
      bannerMessage = sessionExpiredMessage; // CA-12
      bannerKind = MessageBannerKind.info;
    } else {
      bannerMessage = null;
      bannerKind = MessageBannerKind.error;
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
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
                      Icon(
                        Icons.forum_outlined,
                        size: 56,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Iniciar sesión',
                        style: theme.textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Bienvenido a DocAgents',
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      if (bannerMessage != null) ...[
                        MessageBanner(message: bannerMessage, kind: bannerKind),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _email,
                        enabled: !loading,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [
                          AutofillHints.email,
                          AutofillHints.username,
                        ],
                        validator: AuthValidators.loginEmail,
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
                        validator: AuthValidators.loginPassword,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 24),
                      LoadingButton(
                        label: 'Iniciar sesión',
                        loading: loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () => context.push(AppRoutes.register),
                        child: const Text('¿No tienes cuenta? Crea una'),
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
