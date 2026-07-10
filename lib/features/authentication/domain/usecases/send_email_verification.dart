// lib/feature/authentication/domain/usecases/send_email_verification.dart

import 'package:dartz/dartz.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class SendEmailVerification {
  final AuthenticationRepository repository;

  SendEmailVerification(this.repository);

  Future<Either<AuthFailure, Unit>> call() {
    return repository.sendEmailVerification();
  }
}
