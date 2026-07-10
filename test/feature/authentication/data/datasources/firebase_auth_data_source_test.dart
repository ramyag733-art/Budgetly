// test/feature/authentication/data/datasources/firebase_auth_data_source_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:budgetly/features/authentication/data/datasources/firebase_auth_data_source.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as domain;

class MockFirebaseAuth extends Mock implements firebase.FirebaseAuth {}

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

class MockAppCheck extends Mock implements FirebaseAppCheck {}

class MockUser extends Mock implements firebase.User {}

class MockUserCredential extends Mock implements firebase.UserCredential {}

class MockGoogleSignInAccount extends Mock implements GoogleSignInAccount {}

class MockGoogleSignInAuthentication extends Mock
    implements GoogleSignInAuthentication {}

// Fake for AuthCredential used with any()
class FakeAuthCredential extends Fake implements firebase.AuthCredential {}

void main() {
  late MockFirebaseAuth mockAuth;
  late MockGoogleSignIn mockGoogleSignIn;
  late MockAppCheck mockAppCheck;
  late FirebaseAuthDataSource dataSource;

  setUpAll(() {
    // Register fallback for AuthCredential used with any() matcher.
    registerFallbackValue(FakeAuthCredential());
  });

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockGoogleSignIn = MockGoogleSignIn();
    mockAppCheck = MockAppCheck();
    dataSource = FirebaseAuthDataSource(
      auth: mockAuth,
      googleSignIn: mockGoogleSignIn,
      appCheck: mockAppCheck,
    );
  });

  group('Email/Password', () {
    test('signInWithEmail returns domain user on success', () async {
      final mockUser = MockUser();
      final mockCred = MockUserCredential();
      when(() => mockUser.uid).thenReturn('uid123');
      when(() => mockUser.email).thenReturn('test@example.com');
      when(() => mockUser.displayName).thenReturn('Test User');
      when(() => mockUser.photoURL).thenReturn('http://avatar');
      when(() => mockUser.isAnonymous).thenReturn(false);
      when(() => mockUser.emailVerified).thenReturn(true);
      when(() => mockCred.user).thenReturn(mockUser);
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => mockCred);

      final result = await dataSource.signInWithEmail(
        'test@example.com',
        'password',
      );
      expect(result, isA<domain.User>());
      expect(result.uid, 'uid123');
      expect(result.email, 'test@example.com');
    });

    test('signInWithEmail throws FirebaseAuthException on failure', () async {
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(
        firebase.FirebaseAuthException(
          code: 'user-not-found',
          message: 'User not found',
        ),
      );

      expect(
        () => dataSource.signInWithEmail('missing@example.com', 'pass'),
        throwsA(isA<firebase.FirebaseAuthException>()),
      );
    });
  });

  group('Google Sign-In', () {
    test('signInWithGoogle performs sign-in flow', () async {
      final mockAccount = MockGoogleSignInAccount();
      final mockGoogleAuth = MockGoogleSignInAuthentication();
      // Mock Google Sign-In flow.
      when(
        () => mockGoogleSignIn.signIn(),
      ).thenAnswer((_) async => mockAccount);
      when(
        () => mockAccount.authentication,
      ).thenAnswer((_) async => mockGoogleAuth);
      when(() => mockGoogleAuth.accessToken).thenReturn('access-token');
      when(() => mockGoogleAuth.idToken).thenReturn('id-token');
      // Mock Firebase sign-in with credential.
      final mockUser = MockUser();
      final mockUserCredential = MockUserCredential();
      when(() => mockUser.uid).thenReturn('uid123');
      when(() => mockUser.email).thenReturn('test@example.com');
      when(() => mockUser.displayName).thenReturn('Test User');
      when(() => mockUser.photoURL).thenReturn('http://avatar');
      when(() => mockUser.isAnonymous).thenReturn(false);
      when(() => mockUser.emailVerified).thenReturn(true);
      when(() => mockUserCredential.user).thenReturn(mockUser);
      when(
        () => mockAuth.signInWithCredential(any()),
      ).thenAnswer((_) async => mockUserCredential);
      await dataSource.signInWithGoogle();
      verify(() => mockGoogleSignIn.signIn()).called(1);
      verify(() => mockAuth.signInWithCredential(any())).called(1);
    });
  });

  test('initializeAppCheck activates App Check', () async {
    when(() => mockAppCheck.activate()).thenAnswer((_) async {});
    await dataSource.initializeAppCheck();
    verify(() => mockAppCheck.activate()).called(1);
  });
}
