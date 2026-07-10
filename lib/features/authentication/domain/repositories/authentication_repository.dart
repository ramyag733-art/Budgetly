// lib/feature/authentication/domain/repositories/authentication_repository.dart

import 'package:dartz/dartz.dart';
import '../entities/user.dart';
import '../failures/auth_failure.dart';

abstract class AuthenticationRepository {
  /// Stream of the current Firebase user (null when signed out).
  Stream<User?> authStateChanges();

  Future<Either<AuthFailure, User>> signUpWithEmail(
    String email,
    String password,
  );
  Future<Either<AuthFailure, User>> signInWithEmail(
    String email,
    String password,
  );
  Future<Either<AuthFailure, User>> signInAnonymously();
  Future<Either<AuthFailure, User>> linkAnonymousToEmail(
    String email,
    String password,
  );
  Future<Either<AuthFailure, User>> linkAnonymousToGoogle();
  Future<Either<AuthFailure, Unit>> signInWithGoogle();
  Future<Either<AuthFailure, Unit>> sendPasswordReset(String email);
  Future<Either<AuthFailure, Unit>> sendEmailVerification();
  Future<Either<AuthFailure, Unit>> signOut();
  Future<Either<AuthFailure, User>> getCurrentUser();
}
