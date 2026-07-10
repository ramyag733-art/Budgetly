// lib/feature/authentication/data/repositories/authentication_repository_impl.dart

import 'package:budgetly/features/authentication/domain/entities/user.dart';
import 'package:budgetly/features/authentication/domain/failures/auth_failure.dart';
import 'package:budgetly/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:budgetly/features/authentication/data/datasources/firebase_auth_data_source.dart';
import 'package:budgetly/features/authentication/data/local/local_user_persistence.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;

/// Concrete implementation of [AuthenticationRepository] that delegates to
/// [FirebaseAuthDataSource] for remote operations and uses Drift via
/// [AppDatabase] for local caching.
class AuthenticationRepositoryImpl implements AuthenticationRepository {
  final FirebaseAuthDataSource _remote;
  final LocalUserPersistence _local;
  String? _lastUid;

  AuthenticationRepositoryImpl({
    required FirebaseAuthDataSource remote,
    required LocalUserPersistence local,
    bool enableAutoInit = true,
  }) : _remote = remote,
       _local = local {
    if (enableAutoInit) {
      _initialize();
    }
  }

  Future<void> _initialize() async {
    await _remote.initializeAppCheck();
    try {
      final user = await _remote.getCurrentUser();
      await _cacheUser(user);
    } catch (_) {
      // No user signed in; ignore.
    }
  }

  // Helper to map Firebase exceptions to domain failures.
  AuthFailure _mapException(firebase.FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return NetworkFailure();
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
      case 'email-already-in-use':
        return InvalidCredentialsFailure();
      case 'user-cancelled':
        return UserCancelledFailure();
      case 'requires-recent-login':
        return UnknownFailure('Recent login required');
      default:
        return UnknownFailure(e.message ?? 'Unknown auth error');
    }
  }

  // Cache user locally and store uid for offline fallback.
  Future<void> _cacheUser(User user) async {
    _lastUid = user.uid;
    await _local.upsertUser(user);
  }

  @override
  Stream<User?> authStateChanges() {
    return _remote.authStateChanges().map(
      (firebaseUser) =>
          firebaseUser != null ? _remote.fromFirebaseUser(firebaseUser) : null,
    );
  }

  @override
  Future<Either<AuthFailure, User>> signUpWithEmail(
    String email,
    String password,
  ) async {
    try {
      final user = await _remote.signUpWithEmail(email, password);
      await _cacheUser(user);
      return Right(user);
    } on firebase.FirebaseAuthException catch (e) {
      return Left(_mapException(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, User>> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      final user = await _remote.signInWithEmail(email, password);
      await _cacheUser(user);
      return Right(user);
    } on firebase.FirebaseAuthException catch (e) {
      return Left(_mapException(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, User>> signInAnonymously() async {
    try {
      final user = await _remote.signInAnonymously();
      await _cacheUser(user);
      return Right(user);
    } on firebase.FirebaseAuthException catch (e) {
      return Left(_mapException(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, User>> linkAnonymousToEmail(
    String email,
    String password,
  ) async {
    try {
      final user = await _remote.linkAnonymousToEmail(email, password);
      await _cacheUser(user);
      return Right(user);
    } on firebase.FirebaseAuthException {
      return Left(LinkingFailedFailure());
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, User>> linkAnonymousToGoogle() async {
    try {
      final user = await _remote.linkAnonymousToGoogle();
      await _cacheUser(user);
      return Right(user);
    } on firebase.FirebaseAuthException {
      return Left(LinkingFailedFailure());
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> signInWithGoogle() async {
    try {
      await _remote.signInWithGoogle();
      // After Google sign‑in, fetch the current user and cache it.
      final user = await _remote.getCurrentUser();
      await _cacheUser(user);
      return const Right(unit);
    } on firebase.FirebaseAuthException catch (e) {
      return Left(_mapException(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> sendPasswordReset(String email) async {
    try {
      await _remote.sendPasswordReset(email);
      return const Right(unit);
    } on firebase.FirebaseAuthException catch (e) {
      return Left(_mapException(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> sendEmailVerification() async {
    try {
      await _remote.sendEmailVerification();
      return const Right(unit);
    } on firebase.FirebaseAuthException catch (e) {
      return Left(_mapException(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> signOut() async {
    try {
      await _remote.signOut();
      await _local.clearAll();
      _lastUid = null;
      return const Right(unit);
    } on firebase.FirebaseAuthException catch (e) {
      return Left(_mapException(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, User>> getCurrentUser() async {
    try {
      final user = await _remote.getCurrentUser();
      await _cacheUser(user);
      return Right(user);
    } on firebase.FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed' && _lastUid != null) {
        final cached = await _local.getUser(_lastUid!);
        if (cached != null) return Right(cached);
      }
      return Left(_mapException(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
