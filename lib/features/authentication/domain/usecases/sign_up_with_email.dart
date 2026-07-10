// lib/feature/authentication/domain/usecases/sign_up_with_email.dart

import 'package:dartz/dartz.dart';
import '../entities/user.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class SignUpWithEmail {
  final AuthenticationRepository repository;

  SignUpWithEmail(this.repository);

  Future<Either<AuthFailure, User>> call(String email, String password) {
    return repository.signUpWithEmail(email, password);
  }
}
