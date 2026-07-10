// lib/feature/authentication/presentation/widgets/auth_text_field.dart

import 'package:flutter/material.dart';

/// Reusable text field for authentication forms.
/// Supports validation, autofill hints and adapts to theme.
class AuthTextField extends StatelessWidget {
  final String labelText;
  final String? hintText;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool autofocus;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;
  final bool obscureText;
  final Iterable<String>? autofillHints;

  const AuthTextField({
    Key? key,
    required this.labelText,
    this.hintText,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.autofocus = false,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.obscureText = false,
    this.autofillHints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        border: const OutlineInputBorder(),
      ),
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: (_) => onSubmitted?.call(),
      obscureText: obscureText,
      autofocus: autofocus,
      autofillHints: autofillHints,
      style: theme.textTheme.bodyLarge,
    );
  }
}
