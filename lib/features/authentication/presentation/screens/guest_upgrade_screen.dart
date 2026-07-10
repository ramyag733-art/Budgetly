// lib/feature/authentication/presentation/screens/guest_upgrade_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_use_cases.dart';
import 'package:budgetly/features/authentication/presentation/screens/sign_in_screen.dart'; // for AuthFailureMessage extension
import 'package:budgetly/features/authentication/presentation/widgets/auth_header.dart';
import 'package:budgetly/features/authentication/presentation/widgets/auth_password_field.dart';
import 'package:budgetly/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:budgetly/features/authentication/presentation/widgets/auth_text_field.dart';

class GuestUpgradeScreen extends ConsumerStatefulWidget {
  const GuestUpgradeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<GuestUpgradeScreen> createState() => _GuestUpgradeScreenState();
}

class _GuestUpgradeScreenState extends ConsumerState<GuestUpgradeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _linkEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final usecases = ref.read(authUseCasesProvider);
    final result = await usecases.linkAnonymousToEmail(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold((failure) => _showError(failure.message), (_) {
      _showMessage('Account upgraded successfully!');
      context.go('/home');
    });
  }

  Future<void> _linkGoogle() async {
    setState(() => _isLoading = true);
    final usecases = ref.read(authUseCasesProvider);
    final result = await usecases.linkAnonymousToGoogle();

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold((failure) => _showError(failure.message), (_) {
      _showMessage('Account upgraded successfully!');
      context.go('/home');
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showMessage(String message) {
    final emeraldGreen = const Color(0xFF0CA678);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: emeraldGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final emeraldGreen = const Color(0xFF0CA678);
    final skyBlue = const Color(0xFF1390D8);

    return AuthScaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(
                    title: 'Secure Your Account',
                    subtitle:
                        'Link your local profile to email or Google to prevent data loss and enable syncing.',
                  ),
                  AuthTextField(
                    labelText: 'Email Address',
                    hintText: 'name@example.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(val.trim())) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthPasswordField(
                    labelText: 'Password',
                    controller: _passwordController,
                    validator: (val) {
                      if (val == null || val.isEmpty) {
                        return 'Please enter a password';
                      }
                      if (val.length < 6) {
                        return 'Password must be at least 6 characters long';
                      }
                      return null;
                    },
                    onSubmitted: _linkEmail,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _linkEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: emeraldGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      'Link Email Account',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: Divider(color: theme.dividerColor)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR LINK WITH',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: theme.dividerColor)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _linkGoogle,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: theme.dividerColor),
                    ),
                    icon: const Icon(Icons.g_mobiledata, size: 28),
                    label: const Text('Link Google Account'),
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () => context.go('/home'),
                    style: TextButton.styleFrom(foregroundColor: skyBlue),
                    child: const Text('Maybe Later (Back to Dashboard)'),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black26,
                child: Center(
                  child: CircularProgressIndicator(color: emeraldGreen),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
