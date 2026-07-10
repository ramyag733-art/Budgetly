// lib/feature/authentication/domain/usecases/link_anonymous_to_email.dart

import 'package:dartz/dartz.dart';
import '../entities/user.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class LinkAnonymousToEmail {
  final AuthenticationRepository repository;

  LinkAnonymousToEmail(this.repository);

  Future<Either<AuthFailure, User>> call(String email, String password) {
    return repository.linkAnonymousToEmail(email, password);
  }
}
