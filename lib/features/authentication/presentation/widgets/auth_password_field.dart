// lib/feature/authentication/presentation/widgets/auth_password_field.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Password field with a toggle to show/hide the password.
class AuthPasswordField extends ConsumerStatefulWidget {
  final String labelText;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final VoidCallback? onSubmitted;

  const AuthPasswordField({
    Key? key,
    required this.labelText,
    required this.controller,
    this.validator,
    this.onSubmitted,
  }) : super(key: key);

  @override
  ConsumerState<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends ConsumerState<AuthPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      decoration: InputDecoration(
        labelText: widget.labelText,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _obscure = !_obscure),
          tooltip: _obscure ? 'Show password' : 'Hide password',
        ),
      ),
      obscureText: _obscure,
      validator: widget.validator,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
    );
  }
}
