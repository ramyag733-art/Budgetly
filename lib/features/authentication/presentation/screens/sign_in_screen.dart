// lib/feature/authentication/presentation/screens/sign_in_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/features/authentication/domain/failures/auth_failure.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_use_cases.dart';
import 'package:budgetly/features/authentication/presentation/widgets/auth_header.dart';
import 'package:budgetly/features/authentication/presentation/widgets/auth_password_field.dart';
import 'package:budgetly/features/authentication/presentation/widgets/auth_scaffold.dart';
import 'package:budgetly/features/authentication/presentation/widgets/auth_text_field.dart';

/// Helper extension to map [AuthFailure]s to localized user-friendly strings.
extension AuthFailureMessage on AuthFailure {
  String get message {
    if (this is NetworkFailure) {
      return 'Network connection failed. Please check your internet connection.';
    }
    if (this is InvalidCredentialsFailure) {
      return 'Invalid email or password. Please try again.';
    }
    if (this is UserCancelledFailure) {
      return 'Sign‑in was cancelled.';
    }
    if (this is EmailNotVerifiedFailure) {
      return 'Please verify your email address before continuing.';
    }
    if (this is LinkingFailedFailure) {
      return 'Failed to link account. This account might already be in use.';
    }
    if (this is UnknownFailure) {
      return (this as UnknownFailure).message;
    }
    return 'An unexpected authentication error occurred.';
  }
}

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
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

  Future<void> _signInWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final usecases = ref.read(authUseCasesProvider);
    final result = await usecases.signInWithEmail(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      (failure) => _showError(failure.message),
      (_) => context.go('/home'),
    );
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    final usecases = ref.read(authUseCasesProvider);
    final result = await usecases.signInWithGoogle();

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      (failure) => _showError(failure.message),
      (_) => context.go('/home'),
    );
  }

  Future<void> _signInAnonymously() async {
    setState(() => _isLoading = true);
    final usecases = ref.read(authUseCasesProvider);
    final result = await usecases.signInAnonymously();

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      (failure) => _showError(failure.message),
      (_) => context.go('/home'),
    );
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Premium color definitions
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
                    title: 'Welcome Back',
                    subtitle:
                        'Sign in to access your budget and tracking tools.',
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
                        return 'Please enter your password';
                      }
                      return null;
                    },
                    onSubmitted: _signInWithEmail,
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.go('/auth/forgot-password'),
                      style: TextButton.styleFrom(foregroundColor: skyBlue),
                      child: const Text('Forgot Password?'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _signInWithEmail,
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
                      'Sign In',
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
                          'OR CONTINUE WITH',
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
                    onPressed: _isLoading ? null : _signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: theme.dividerColor),
                    ),
                    icon: const Icon(Icons.g_mobiledata, size: 28),
                    label: const Text('Sign in with Google'),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: _isLoading ? null : _signInAnonymously,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      foregroundColor: theme.hintColor,
                    ),
                    icon: const Icon(Icons.person_outline),
                    label: const Text('Continue as Guest (Local Only)'),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: TextStyle(color: theme.hintColor),
                      ),
                      TextButton(
                        onPressed: () => context.go('/auth/sign-up'),
                        style: TextButton.styleFrom(
                          foregroundColor: emeraldGreen,
                        ),
                        child: const Text('Sign Up'),
                      ),
                    ],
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
