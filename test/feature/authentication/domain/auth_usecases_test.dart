// test/feature/authentication/domain/auth_usecases_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:budgetly/features/authentication/domain/entities/user.dart';
import 'package:budgetly/features/authentication/domain/failures/auth_failure.dart';
import 'package:budgetly/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_up_with_email.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_in_with_email.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_in_anonymously.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_in_with_google.dart';
import 'package:budgetly/features/authentication/domain/usecases/link_anonymous_to_email.dart';
import 'package:budgetly/features/authentication/domain/usecases/link_anonymous_to_google.dart';
import 'package:budgetly/features/authentication/domain/usecases/send_password_reset.dart';
import 'package:budgetly/features/authentication/domain/usecases/send_email_verification.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_out.dart';
import 'package:budgetly/features/authentication/domain/usecases/get_current_user.dart';

class MockAuthenticationRepository extends Mock
    implements AuthenticationRepository {}

void main() {
  late MockAuthenticationRepository mockRepository;
  late SignUpWithEmail signUpWithEmail;
  late SignInWithEmail signInWithEmail;
  late SignInAnonymously signInAnonymously;
  late SignInWithGoogle signInWithGoogle;
  late LinkAnonymousToEmail linkAnonymousToEmail;
  late LinkAnonymousToGoogle linkAnonymousToGoogle;
  late SendPasswordReset sendPasswordReset;
  late SendEmailVerification sendEmailVerification;
  late SignOut signOut;
  late GetCurrentUser getCurrentUser;

  setUp(() {
    mockRepository = MockAuthenticationRepository();
    signUpWithEmail = SignUpWithEmail(mockRepository);
    signInWithEmail = SignInWithEmail(mockRepository);
    signInAnonymously = SignInAnonymously(mockRepository);
    signInWithGoogle = SignInWithGoogle(mockRepository);
    linkAnonymousToEmail = LinkAnonymousToEmail(mockRepository);
    linkAnonymousToGoogle = LinkAnonymousToGoogle(mockRepository);
    sendPasswordReset = SendPasswordReset(mockRepository);
    sendEmailVerification = SendEmailVerification(mockRepository);
    signOut = SignOut(mockRepository);
    getCurrentUser = GetCurrentUser(mockRepository);
  });

  const tUser = User(
    uid: 'uid123',
    email: 'test@example.com',
    displayName: 'Tester',
    photoUrl: null,
    isAnonymous: false,
    isEmailVerified: true,
  );

  group('User entity', () {
    test('should have value equality', () {
      const user1 = User(
        uid: 'uid123',
        email: 'a@b.com',
        isAnonymous: false,
        isEmailVerified: false,
      );
      const user2 = User(
        uid: 'uid123',
        email: 'a@b.com',
        isAnonymous: false,
        isEmailVerified: false,
      );
      expect(user1, equals(user2));
    });

    test('copyWith should replace only provided fields', () {
      final copied = tUser.copyWith(email: 'new@example.com');
      expect(copied.email, 'new@example.com');
      expect(copied.uid, tUser.uid);
    });
  });

  group('SignUpWithEmail', () {
    const email = 'new@example.com';
    const password = 'Password123';
    test('should forward call to repository and return success', () async {
      when(
        () => mockRepository.signUpWithEmail(email, password),
      ).thenAnswer((_) async => Right(tUser));
      final result = await signUpWithEmail(email, password);
      expect(result, Right<AuthFailure, User>(tUser));
      verify(() => mockRepository.signUpWithEmail(email, password)).called(1);
    });

    test('should return failure when repository fails', () async {
      final failure = InvalidCredentialsFailure();
      when(
        () => mockRepository.signUpWithEmail(email, password),
      ).thenAnswer((_) async => Left(failure));
      final result = await signUpWithEmail(email, password);
      expect(result, Left<AuthFailure, User>(failure));
    });
  });

  group('SignInWithEmail', () {
    const email = 'login@example.com';
    const password = 'Secret123';
    test('success path', () async {
      when(
        () => mockRepository.signInWithEmail(email, password),
      ).thenAnswer((_) async => Right(tUser));
      final result = await signInWithEmail(email, password);
      expect(result, Right<AuthFailure, User>(tUser));
      verify(() => mockRepository.signInWithEmail(email, password)).called(1);
    });

    test('failure path', () async {
      final failure = InvalidCredentialsFailure();
      when(
        () => mockRepository.signInWithEmail(email, password),
      ).thenAnswer((_) async => Left(failure));
      final result = await signInWithEmail(email, password);
      expect(result, Left<AuthFailure, User>(failure));
    });
  });

  group('SignInAnonymously', () {
    test('returns user on success', () async {
      when(
        () => mockRepository.signInAnonymously(),
      ).thenAnswer((_) async => Right(tUser));
      final result = await signInAnonymously();
      expect(result, Right<AuthFailure, User>(tUser));
      verify(() => mockRepository.signInAnonymously()).called(1);
    });

    test('propagates failure', () async {
      final failure = NetworkFailure();
      when(
        () => mockRepository.signInAnonymously(),
      ).thenAnswer((_) async => Left(failure));
      final result = await signInAnonymously();
      expect(result, Left<AuthFailure, User>(failure));
    });
  });

  group('SignInWithGoogle', () {
    test('success (unit) case', () async {
      when(
        () => mockRepository.signInWithGoogle(),
      ).thenAnswer((_) async => const Right(unit));
      final result = await signInWithGoogle();
      expect(result, const Right<AuthFailure, Unit>(unit));
      verify(() => mockRepository.signInWithGoogle()).called(1);
    });

    test('failure case', () async {
      final failure = NetworkFailure();
      when(
        () => mockRepository.signInWithGoogle(),
      ).thenAnswer((_) async => Left(failure));
      final result = await signInWithGoogle();
      expect(result, Left<AuthFailure, Unit>(failure));
    });
  });

  group('LinkAnonymousToEmail', () {
    const email = 'link@example.com';
    const password = 'Pass123';
    test('success', () async {
      when(
        () => mockRepository.linkAnonymousToEmail(email, password),
      ).thenAnswer((_) async => Right(tUser));
      final result = await linkAnonymousToEmail(email, password);
      expect(result, Right<AuthFailure, User>(tUser));
      verify(
        () => mockRepository.linkAnonymousToEmail(email, password),
      ).called(1);
    });
    test('failure', () async {
      final failure = LinkingFailedFailure();
      when(
        () => mockRepository.linkAnonymousToEmail(email, password),
      ).thenAnswer((_) async => Left(failure));
      final result = await linkAnonymousToEmail(email, password);
      expect(result, Left<AuthFailure, User>(failure));
    });
  });

  group('LinkAnonymousToGoogle', () {
    test('success', () async {
      when(
        () => mockRepository.linkAnonymousToGoogle(),
      ).thenAnswer((_) async => Right(tUser));
      final result = await linkAnonymousToGoogle();
      expect(result, Right<AuthFailure, User>(tUser));
      verify(() => mockRepository.linkAnonymousToGoogle()).called(1);
    });
    test('failure', () async {
      final failure = LinkingFailedFailure();
      when(
        () => mockRepository.linkAnonymousToGoogle(),
      ).thenAnswer((_) async => Left(failure));
      final result = await linkAnonymousToGoogle();
      expect(result, Left<AuthFailure, User>(failure));
    });
  });

  group('SendPasswordReset', () {
    const email = 'reset@example.com';
    test('success', () async {
      when(
        () => mockRepository.sendPasswordReset(email),
      ).thenAnswer((_) async => const Right(unit));
      final result = await sendPasswordReset(email);
      expect(result, const Right<AuthFailure, Unit>(unit));
      verify(() => mockRepository.sendPasswordReset(email)).called(1);
    });
    test('failure', () async {
      final failure = NetworkFailure();
      when(
        () => mockRepository.sendPasswordReset(email),
      ).thenAnswer((_) async => Left(failure));
      final result = await sendPasswordReset(email);
      expect(result, Left<AuthFailure, Unit>(failure));
    });
  });

  group('SendEmailVerification', () {
    test('success', () async {
      when(
        () => mockRepository.sendEmailVerification(),
      ).thenAnswer((_) async => const Right(unit));
      final result = await sendEmailVerification();
      expect(result, const Right<AuthFailure, Unit>(unit));
      verify(() => mockRepository.sendEmailVerification()).called(1);
    });
    test('failure', () async {
      final failure = NetworkFailure();
      when(
        () => mockRepository.sendEmailVerification(),
      ).thenAnswer((_) async => Left(failure));
      final result = await sendEmailVerification();
      expect(result, Left<AuthFailure, Unit>(failure));
    });
  });

  group('SignOut', () {
    test('success', () async {
      when(
        () => mockRepository.signOut(),
      ).thenAnswer((_) async => const Right(unit));
      final result = await signOut();
      expect(result, const Right<AuthFailure, Unit>(unit));
      verify(() => mockRepository.signOut()).called(1);
    });
    test('failure', () async {
      final failure = UnknownFailure('error');
      when(
        () => mockRepository.signOut(),
      ).thenAnswer((_) async => Left(failure));
      final result = await signOut();
      expect(result, Left<AuthFailure, Unit>(failure));
    });
  });

  group('GetCurrentUser', () {
    test('returns user when signed in', () async {
      when(
        () => mockRepository.getCurrentUser(),
      ).thenAnswer((_) async => Right(tUser));
      final result = await getCurrentUser();
      expect(result, Right<AuthFailure, User>(tUser));
      verify(() => mockRepository.getCurrentUser()).called(1);
    });
    test('propagates failure', () async {
      final failure = UnknownFailure('no user');
      when(
        () => mockRepository.getCurrentUser(),
      ).thenAnswer((_) async => Left(failure));
      final result = await getCurrentUser();
      expect(result, Left<AuthFailure, User>(failure));
    });
  });
}
