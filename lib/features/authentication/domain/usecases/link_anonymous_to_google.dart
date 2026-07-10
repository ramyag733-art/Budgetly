// lib/feature/authentication/domain/usecases/link_anonymous_to_google.dart

import 'package:dartz/dartz.dart';
import '../entities/user.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class LinkAnonymousToGoogle {
  final AuthenticationRepository repository;

  LinkAnonymousToGoogle(this.repository);

  Future<Either<AuthFailure, User>> call() {
    return repository.linkAnonymousToGoogle();
  }
}
