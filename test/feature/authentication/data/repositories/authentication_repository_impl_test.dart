// test/feature/authentication/data/repositories/authentication_repository_impl_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:budgetly/features/authentication/data/datasources/firebase_auth_data_source.dart';
import 'package:budgetly/features/authentication/data/local/local_user_persistence.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as domain;
import 'package:budgetly/features/authentication/domain/failures/auth_failure.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;

class MockRemote extends Mock implements FirebaseAuthDataSource {}

class MockLocal extends Mock implements LocalUserPersistence {}

void main() {
  late MockRemote mockRemote;
  late MockLocal mockLocal;
  late AuthenticationRepositoryImpl repo;

  final testUser = domain.User(
    uid: 'uid123',
    email: 'test@example.com',
    displayName: 'Test User',
    photoUrl: 'http://avatar',
    isAnonymous: false,
    isEmailVerified: true,
  );

  setUpAll(() {
    // Provide a fallback User instance for mocktail's any() matcher.
    registerFallbackValue(
      domain.User(
        uid: '',
        email: '',
        displayName: '',
        photoUrl: '',
        isAnonymous: false,
        isEmailVerified: false,
      ),
    );
  });

  setUp(() async {
    mockRemote = MockRemote();
    mockLocal = MockLocal();
    // Stub App Check initialization.
    when(() => mockRemote.initializeAppCheck()).thenAnswer((_) async {});
    // Stub getCurrentUser for repository init.
    when(() => mockRemote.getCurrentUser()).thenAnswer((_) async => testUser);
    // Stub local upsertUser called during init.
    when(() => mockLocal.upsertUser(any())).thenAnswer((_) async {});
    repo = AuthenticationRepositoryImpl(
      remote: mockRemote,
      local: mockLocal,
      enableAutoInit: false,
    );
  });

  group('Sign Up / Sign In', () {
    test('signUpWithEmail returns Right(user) on success', () async {
      when(
        () => mockRemote.signUpWithEmail(any(), any()),
      ).thenAnswer((_) async => testUser);
      when(() => mockLocal.upsertUser(any())).thenAnswer((_) async {});

      final result = await repo.signUpWithEmail('test@example.com', 'password');
      expect(result, isA<Right<AuthFailure, domain.User>>());
      expect(result.getOrElse(() => testUser).uid, 'uid123');
      verify(
        () => mockRemote.signUpWithEmail('test@example.com', 'password'),
      ).called(1);
      verify(() => mockLocal.upsertUser(testUser)).called(1);
    });

    test(
      'signInWithEmail propagates FirebaseAuthException as Failure',
      () async {
        when(
          () => mockRemote.signInWithEmail(any(), any()),
        ).thenThrow(firebase.FirebaseAuthException(code: 'wrong-password'));

        final result = await repo.signInWithEmail('test@example.com', 'wrong');
        expect(result, isA<Left<AuthFailure, domain.User>>());
        expect(
          result.swap().getOrElse(() => UnknownFailure('')).runtimeType,
          InvalidCredentialsFailure,
        );
      },
    );
  });

  group('Anonymous & Linking', () {
    test('signInAnonymously caches user', () async {
      when(
        () => mockRemote.signInAnonymously(),
      ).thenAnswer((_) async => testUser);
      when(() => mockLocal.upsertUser(any())).thenAnswer((_) async {});

      final result = await repo.signInAnonymously();
      expect(result, isA<Right<AuthFailure, domain.User>>());
      verify(() => mockRemote.signInAnonymously()).called(1);
    });

    test(
      'linkAnonymousToEmail returns LinkingFailedFailure on Firebase error',
      () async {
        when(() => mockRemote.linkAnonymousToEmail(any(), any())).thenThrow(
          firebase.FirebaseAuthException(code: 'provider-already-linked'),
        );

        final result = await repo.linkAnonymousToEmail(
          'email@example.com',
          'pwd',
        );
        expect(result, isA<Left<AuthFailure, domain.User>>());
        expect(
          result.swap().getOrElse(() => UnknownFailure('')).runtimeType,
          LinkingFailedFailure,
        );
      },
    );
  });

  group('Google Sign-In', () {
    test('signInWithGoogle returns Right(unit) on success', () async {
      when(() => mockRemote.signInWithGoogle()).thenAnswer((_) async {});
      when(() => mockRemote.getCurrentUser()).thenAnswer((_) async => testUser);
      when(() => mockLocal.upsertUser(any())).thenAnswer((_) async {});

      final result = await repo.signInWithGoogle();
      expect(result, isA<Right<AuthFailure, Unit>>());
      verify(() => mockRemote.signInWithGoogle()).called(1);
    });
  });

  group('Password Reset / Email Verification', () {
    test('sendPasswordReset returns Right(unit)', () async {
      when(() => mockRemote.sendPasswordReset(any())).thenAnswer((_) async {});
      final result = await repo.sendPasswordReset('test@example.com');
      expect(result, isA<Right<AuthFailure, Unit>>());
    });

    test('sendEmailVerification returns Right(unit)', () async {
      when(() => mockRemote.sendEmailVerification()).thenAnswer((_) async {});
      final result = await repo.sendEmailVerification();
      expect(result, isA<Right<AuthFailure, Unit>>());
    });
  });

  group('Sign Out', () {
    test('signOut clears local cache and returns Right(unit)', () async {
      when(() => mockRemote.signOut()).thenAnswer((_) async {});
      when(() => mockLocal.clearAll()).thenAnswer((_) async {});
      final result = await repo.signOut();
      expect(result, isA<Right<AuthFailure, Unit>>());
      verify(() => mockRemote.signOut()).called(1);
      verify(() => mockLocal.clearAll()).called(1);
    });
  });

  group('Get Current User', () {
    test('returns cached user on network failure', () async {
      // Simulate network failure
      when(() => mockRemote.getCurrentUser()).thenThrow(
        firebase.FirebaseAuthException(code: 'network-request-failed'),
      );
      // Cached user info
      when(() => mockLocal.getUser('uid123')).thenAnswer((_) async => testUser);
      // Set internal lastUid via private method not accessible; instead we call signInAnonymously to set it.
      when(
        () => mockRemote.signInAnonymously(),
      ).thenAnswer((_) async => testUser);
      when(() => mockLocal.upsertUser(any())).thenAnswer((_) async {});
      await repo.signInAnonymously(); // caches uid
      final result = await repo.getCurrentUser();
      expect(result, isA<Right<AuthFailure, domain.User>>());
      expect(result.getOrElse(() => testUser).uid, 'uid123');
    });
  });
}
