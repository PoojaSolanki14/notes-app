import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../widgets/auth_form_field.dart';
import '../widgets/doodles.dart';
import '../widgets/paper_background.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      AuthLoginRequested(email: _email.text, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: BlocConsumer<AuthBloc, AuthState>(
            listenWhen: (_, _) => ModalRoute.of(context)?.isCurrent ?? true,
            listener: (context, state) {
              if (state is AuthFailure) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            builder: (context, state) {
              final busy = state is AuthInProgress;
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(
                            child: DoodleArt(doodle: Doodle.stack, size: 116),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Notes App',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.displaySmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'a soft little place for your thoughts',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.55,
                              ),
                            ),
                          ),
                          const SizedBox(height: 34),
                          AuthFormField.email(
                            controller: _email,
                            enabled: !busy,
                          ),
                          const SizedBox(height: 14),
                          AuthFormField.password(
                            controller: _password,
                            label: 'your password',
                            enabled: !busy,
                            onSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: 26),
                          FilledButton(
                            onPressed: busy ? null : _submit,
                            child: busy
                                ? const SizedBox.square(
                                    dimension: 21,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Come on in'),
                          ),
                          const SizedBox(height: 4),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const RegisterScreen(),
                                    ),
                                  ),
                            child: const Text('New here? Make an account'),
                          ),
                          const SizedBox(height: 14),
                          const _OrDivider(),
                          const SizedBox(height: 14),
                          OutlinedButton(
                            onPressed: busy
                                ? null
                                : () => context.read<AuthBloc>().add(
                                    const AuthGuestRequested(),
                                  ),
                            child: const Text('Just looking around'),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Guest notes stay on this device and are never saved.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget line() => Expanded(
      child: Container(
        height: 1.4,
        color: theme.colorScheme.outlineVariant,
      ),
    );
    return Row(
      children: [
        line(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text('or', style: theme.textTheme.labelSmall),
        ),
        line(),
      ],
    );
  }
}
