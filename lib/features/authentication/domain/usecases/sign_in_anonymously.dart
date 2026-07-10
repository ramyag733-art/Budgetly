// lib/feature/authentication/domain/usecases/sign_in_anonymously.dart

import 'package:dartz/dartz.dart';
import '../entities/user.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class SignInAnonymously {
  final AuthenticationRepository repository;

  SignInAnonymously(this.repository);

  Future<Either<AuthFailure, User>> call() {
    return repository.signInAnonymously();
  }
}
