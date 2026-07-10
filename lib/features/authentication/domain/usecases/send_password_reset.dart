// lib/feature/authentication/domain/usecases/send_password_reset.dart

import 'package:dartz/dartz.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class SendPasswordReset {
  final AuthenticationRepository repository;

  SendPasswordReset(this.repository);

  Future<Either<AuthFailure, Unit>> call(String email) {
    return repository.sendPasswordReset(email);
  }
}
