// lib/feature/authentication/presentation/providers/auth_providers.dart

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart';
import 'package:budgetly/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_repository_provider.dart';

/// Sealed class representing the current authentication state.
sealed class AuthState {
  const AuthState();

  /// Utility pattern-matching method for clean UI rendering.
  T when<T>({
    required T Function() loading,
    required T Function(User user) authenticated,
    required T Function() unauthenticated,
    required T Function(Object error, StackTrace? stackTrace) error,
  });
}

/// The system is currently checking/loading auth credentials.
class AuthLoading extends AuthState {
  const AuthLoading();

  @override
  T when<T>({
    required T Function() loading,
    required T Function(User user) authenticated,
    required T Function() unauthenticated,
    required T Function(Object error, StackTrace? stackTrace) error,
  }) => loading();
}

/// The user is successfully authenticated.
class AuthAuthenticated extends AuthState {
  final User user;
  const AuthAuthenticated(this.user);

  @override
  T when<T>({
    required T Function() loading,
    required T Function(User user) authenticated,
    required T Function() unauthenticated,
    required T Function(Object error, StackTrace? stackTrace) error,
  }) => authenticated(user);
}

/// The user is not authenticated.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();

  @override
  T when<T>({
    required T Function() loading,
    required T Function(User user) authenticated,
    required T Function() unauthenticated,
    required T Function(Object error, StackTrace? stackTrace) error,
  }) => unauthenticated();
}

/// An error occurred during verification or authentication.
class AuthError extends AuthState {
  final Object error;
  final StackTrace? stackTrace;
  const AuthError(this.error, [this.stackTrace]);

  @override
  T when<T>({
    required T Function() loading,
    required T Function(User user) authenticated,
    required T Function() unauthenticated,
    required T Function(Object error, StackTrace? stackTrace) error,
  }) => error(this.error, stackTrace);
}

/// Notifier that manages [AuthState] by listening to repository user changes.
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthenticationRepository _repository;
  StreamSubscription<User?>? _subscription;

  AuthNotifier(this._repository) : super(const AuthLoading()) {
    _init();
  }

  void _init() {
    _subscription = _repository.authStateChanges().listen(
      (user) {
        if (user != null) {
          state = AuthAuthenticated(user);
        } else {
          state = const AuthUnauthenticated();
        }
      },
      onError: (Object err, StackTrace stack) {
        state = AuthError(err, stack);
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// Global provider for the authentication state.
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
