// lib/feature/authentication/data/datasources/firebase_auth_data_source.dart

import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as domain;

/// Data source that directly interacts with Firebase Auth.
/// All methods return the domain [User] model (or unit) and throw
/// [FirebaseAuthException] which the repository will translate into
/// [AuthFailure]s.
class FirebaseAuthDataSource {
  final firebase.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirebaseAppCheck _appCheck;

  FirebaseAuthDataSource({
    firebase.FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    FirebaseAppCheck? appCheck,
  }) : _auth = auth ?? firebase.FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn(),
       _appCheck = appCheck ?? FirebaseAppCheck.instance;

  /// Stream of Firebase user changes.
  Stream<firebase.User?> authStateChanges() => _auth.authStateChanges();

  /// Convert a [firebase.User] into the domain [User] model.
  domain.User fromFirebaseUser(firebase.User firebaseUser) {
    return domain.User(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
      isAnonymous: firebaseUser.isAnonymous,
      isEmailVerified: firebaseUser.emailVerified,
    );
  }

  Future<domain.User> signUpWithEmail(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return fromFirebaseUser(cred.user!);
  }

  Future<domain.User> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return fromFirebaseUser(cred.user!);
  }

  Future<domain.User> signInAnonymously() async {
    final cred = await _auth.signInAnonymously();
    return fromFirebaseUser(cred.user!);
  }

  Future<domain.User> linkAnonymousToEmail(
    String email,
    String password,
  ) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null)
      throw firebase.FirebaseAuthException(
        code: 'no-current-user',
        message: 'No user is signed in',
      );
    final cred = firebase.EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    final result = await currentUser.linkWithCredential(cred);
    return fromFirebaseUser(result.user!);
  }

  Future<domain.User> linkAnonymousToGoogle() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null)
      throw firebase.FirebaseAuthException(
        code: 'no-current-user',
        message: 'No user is signed in',
      );
    final googleAccount = await _googleSignIn.signIn();
    if (googleAccount == null)
      throw firebase.FirebaseAuthException(
        code: 'cancelled',
        message: 'Google sign‑in cancelled',
      );
    final googleAuth = await googleAccount.authentication;
    final cred = firebase.GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final result = await currentUser.linkWithCredential(cred);
    return fromFirebaseUser(result.user!);
  }

  Future<void> signInWithGoogle() async {
    final googleAccount = await _googleSignIn.signIn();
    if (googleAccount == null) {
      throw firebase.FirebaseAuthException(
        code: 'cancelled',
        message: 'User cancelled Google sign‑in',
      );
    }
    final googleAuth = await googleAccount.authentication;
    final credential = firebase.GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    await _auth.signInWithCredential(credential);
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw firebase.FirebaseAuthException(
        code: 'no-current-user',
        message: 'No user signed in',
      );
    }
    await user.sendEmailVerification();
  }

  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  Future<domain.User> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw firebase.FirebaseAuthException(
        code: 'no-current-user',
        message: 'No user signed in',
      );
    }
    await user.reload();
    final refreshedUser = _auth.currentUser;
    if (refreshedUser == null) {
      throw firebase.FirebaseAuthException(
        code: 'no-current-user',
        message: 'No user signed in after reload',
      );
    }
    return fromFirebaseUser(refreshedUser);
  }

  // Activate Firebase App Check.
  Future<void> initializeAppCheck() async {
    await _appCheck.activate();
  }
}
