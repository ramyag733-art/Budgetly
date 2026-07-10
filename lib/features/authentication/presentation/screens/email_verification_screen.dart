// lib/feature/authentication/presentation/screens/email_verification_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_use_cases.dart';
import 'package:budgetly/features/authentication/presentation/screens/sign_in_screen.dart'; // for AuthFailureMessage extension

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  bool _isResending = false;
  bool _isChecking = false;

  Future<void> _resendVerificationEmail() async {
    setState(() => _isResending = true);
    final usecases = ref.read(authUseCasesProvider);
    final result = await usecases.sendEmailVerification();

    if (!mounted) return;
    setState(() => _isResending = false);

    result.fold(
      (failure) => _showError(failure.message),
      (_) => _showMessage('Verification email resent!'),
    );
  }

  Future<void> _checkVerificationStatus() async {
    setState(() => _isChecking = true);
    final usecases = ref.read(authUseCasesProvider);

    // Refresh user's authentication state on Firebase
    final result = await usecases.getCurrentUser();

    if (!mounted) return;
    setState(() => _isChecking = false);

    result.fold((failure) => _showError(failure.message), (user) {
      if (user.isEmailVerified) {
        _showMessage('Email verified successfully!');
        context.go('/home');
      } else {
        _showError(
          'Email is not verified yet. Please click the link in the email.',
        );
      }
    });
  }

  Future<void> _signOut() async {
    final usecases = ref.read(authUseCasesProvider);
    await usecases.signOut();
    if (mounted) {
      context.go('/auth/sign-in');
    }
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

    return Scaffold(
      backgroundColor: theme.brightness == Brightness.dark
          ? Colors.grey[900]
          : Colors.grey[50],
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.mark_email_read_outlined,
                    size: 96,
                    color: emeraldGreen,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Verify your email',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'We have sent a verification link to your email address. Please click the link in that email to activate your account.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.hintColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _isChecking ? null : _checkVerificationStatus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: emeraldGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: _isChecking
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "I've Verified My Email",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _isResending ? null : _resendVerificationEmail,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: theme.dividerColor),
                    ),
                    child: _isResending
                        ? const CircularProgressIndicator()
                        : const Text('Resend Verification Email'),
                  ),
                  const SizedBox(height: 32),
                  TextButton.icon(
                    onPressed: _signOut,
                    style: TextButton.styleFrom(
                      foregroundColor: theme.hintColor,
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text('Cancel & Sign Out'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
