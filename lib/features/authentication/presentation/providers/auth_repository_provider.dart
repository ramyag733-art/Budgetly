// lib/feature/authentication/presentation/providers/auth_repository_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/data/datasources/firebase_auth_data_source.dart';
import 'package:budgetly/features/authentication/data/local/local_user_persistence.dart';
import 'package:budgetly/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:budgetly/features/authentication/domain/repositories/authentication_repository.dart';

/// Provider for the [FirebaseAuthDataSource].
final firebaseAuthDataSourceProvider = Provider<FirebaseAuthDataSource>((ref) {
  return FirebaseAuthDataSource();
});

/// Provider for the [LocalUserPersistence] (in-memory cached user database).
final localUserPersistenceProvider = Provider<LocalUserPersistence>((ref) {
  return LocalUserPersistence();
});

/// Provider for the concrete [AuthenticationRepository].
final authRepositoryProvider = Provider<AuthenticationRepository>((ref) {
  final remote = ref.watch(firebaseAuthDataSourceProvider);
  final local = ref.watch(localUserPersistenceProvider);
  return AuthenticationRepositoryImpl(remote: remote, local: local);
});
