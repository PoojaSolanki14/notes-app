import 'package:flutter/material.dart';

/// The email/password fields shared by the login and register forms, so
/// validation rules stay identical in both places.
class AuthFormField extends StatefulWidget {
  const AuthFormField._({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.enabled = true,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  factory AuthFormField.email({
    required TextEditingController controller,
    bool enabled = true,
  }) {
    return AuthFormField._(
      controller: controller,
      label: 'your email',
      icon: Icons.alternate_email_rounded,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        final text = (value ?? '').trim();
        if (text.isEmpty) return 'We need an email to find your notes';
        // Deliberately loose — Firebase is the real authority on validity.
        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
          return "That doesn't look like an email";
        }
        return null;
      },
    );
  }

  factory AuthFormField.password({
    required TextEditingController controller,
    bool enabled = true,
    String label = 'a password',
    TextInputAction textInputAction = TextInputAction.done,
    ValueChanged<String>? onSubmitted,
    String? Function(String?)? validator,
  }) {
    return AuthFormField._(
      controller: controller,
      label: label,
      icon: Icons.lock_outline_rounded,
      enabled: enabled,
      obscure: true,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      validator:
          validator ??
          (value) {
            final text = value ?? '';
            if (text.isEmpty) return 'Please enter a password';
            if (text.length < 6) return 'A little longer — six or more';
            return null;
          },
    );
  }

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?) validator;
  final bool enabled;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthFormField> createState() => _AuthFormFieldState();
}

class _AuthFormFieldState extends State<AuthFormField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onSubmitted,
      autocorrect: false,
      style: Theme.of(context).textTheme.bodyLarge,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        hintText: widget.label,
        prefixIcon: Icon(
          widget.icon,
          size: 20,
          color: scheme.onSurface.withValues(alpha: 0.45),
        ),
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: _hidden ? 'Show password' : 'Hide password',
                iconSize: 20,
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: scheme.onSurface.withValues(alpha: 0.45),
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
      ),
      validator: widget.validator,
    );
  }
}
