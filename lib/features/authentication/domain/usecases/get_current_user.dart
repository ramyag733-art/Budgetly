// lib/feature/authentication/domain/usecases/get_current_user.dart

import 'package:dartz/dartz.dart';
import '../entities/user.dart';
import '../failures/auth_failure.dart';
import '../repositories/authentication_repository.dart';

class GetCurrentUser {
  final AuthenticationRepository repository;

  GetCurrentUser(this.repository);

  Future<Either<AuthFailure, User>> call() {
    return repository.getCurrentUser();
  }
}
