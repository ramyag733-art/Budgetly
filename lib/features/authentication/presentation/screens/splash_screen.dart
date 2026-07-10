// lib/feature/authentication/presentation/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';

/// Splash screen displayed on app launch.
///
/// - Shows app branding with a gradient background.
/// - Listens to authentication state via `authStateProvider`.
/// - Navigates to the appropriate route when the auth state is resolved.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AuthState>(authStateProvider, (previous, next) {
      next.when(
        loading: () {},
        authenticated: (_) => _goToHome(context),
        unauthenticated: () => _goToOnboarding(context),
        error: (_, __) => _goToOnboarding(context),
      );
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A90E2), Color(0xFF9013FE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            // Replace with your app logo asset if available.
            Icon(Icons.account_balance_wallet, size: 96, color: Colors.white),
            SizedBox(height: 24),
            Text(
              'Budgetly',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Inter',
              ),
            ),
            SizedBox(height: 12),
            CircularProgressIndicator(color: Colors.white70),
          ],
        ),
      ),
    );
  }

  void _goToHome(BuildContext context) {
    // Clear the navigation stack and go to the dashboard/home.
    context.go('/home');
  }

  void _goToOnboarding(BuildContext context) {
    // Preserve deep link if present – GoRouter will keep it.
    context.go('/onboarding');
  }
}
