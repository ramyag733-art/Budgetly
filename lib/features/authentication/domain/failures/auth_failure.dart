// lib/feature/authentication/domain/failures/auth_failure.dart

import 'package:equatable/equatable.dart';

/// Represents all possible authentication failures.
/// Using a simple sealed hierarchy (no freezed) for clarity.
abstract class AuthFailure extends Equatable {
  const AuthFailure();

  @override
  List<Object?> get props => [];
}

class NetworkFailure extends AuthFailure {}

class InvalidCredentialsFailure extends AuthFailure {}

class UserCancelledFailure extends AuthFailure {}

class EmailNotVerifiedFailure extends AuthFailure {}

class LinkingFailedFailure extends AuthFailure {}

class UnknownFailure extends AuthFailure {
  final String message;
  const UnknownFailure(this.message);

  @override
  List<Object?> get props => [message];
}
