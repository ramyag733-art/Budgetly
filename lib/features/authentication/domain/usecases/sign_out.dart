// lib/feature/authentication/domain/usecases/sign_out.dart

import 'package:dartz/dartz.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class SignOut {
  final AuthenticationRepository repository;

  SignOut(this.repository);

  Future<Either<AuthFailure, Unit>> call() {
    return repository.signOut();
  }
}
