// lib/feature/authentication/domain/usecases/sign_in_with_google.dart

import 'package:dartz/dartz.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class SignInWithGoogle {
  final AuthenticationRepository repository;

  SignInWithGoogle(this.repository);

  Future<Either<AuthFailure, Unit>> call() {
    return repository.signInWithGoogle();
  }
}
