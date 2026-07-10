// lib/feature/authentication/presentation/providers/auth_use_cases.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/domain/usecases/get_current_user.dart';
import 'package:budgetly/features/authentication/domain/usecases/link_anonymous_to_email.dart';
import 'package:budgetly/features/authentication/domain/usecases/link_anonymous_to_google.dart';
import 'package:budgetly/features/authentication/domain/usecases/send_email_verification.dart';
import 'package:budgetly/features/authentication/domain/usecases/send_password_reset.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_in_anonymously.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_in_with_email.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_in_with_google.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_out.dart';
import 'package:budgetly/features/authentication/domain/usecases/sign_up_with_email.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_repository_provider.dart';

/// Aggregates all authentication use‑cases.
class AuthUseCases {
  final GetCurrentUser getCurrentUser;
  final SignInWithEmail signInWithEmail;
  final SignUpWithEmail signUpWithEmail;
  final SignInWithGoogle signInWithGoogle;
  final SignInAnonymously signInAnonymously;
  final LinkAnonymousToEmail linkAnonymousToEmail;
  final LinkAnonymousToGoogle linkAnonymousToGoogle;
  final SendPasswordReset sendPasswordReset;
  final SendEmailVerification sendEmailVerification;
  final SignOut signOut;

  AuthUseCases({
    required this.getCurrentUser,
    required this.signInWithEmail,
    required this.signUpWithEmail,
    required this.signInWithGoogle,
    required this.signInAnonymously,
    required this.linkAnonymousToEmail,
    required this.linkAnonymousToGoogle,
    required this.sendPasswordReset,
    required this.sendEmailVerification,
    required this.signOut,
  });
}

/// Provides a single instance of [AuthUseCases] built on top of the
/// concrete [AuthenticationRepository] implementation.
final authUseCasesProvider = Provider<AuthUseCases>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthUseCases(
    getCurrentUser: GetCurrentUser(repo),
    signInWithEmail: SignInWithEmail(repo),
    signUpWithEmail: SignUpWithEmail(repo),
    signInWithGoogle: SignInWithGoogle(repo),
    signInAnonymously: SignInAnonymously(repo),
    linkAnonymousToEmail: LinkAnonymousToEmail(repo),
    linkAnonymousToGoogle: LinkAnonymousToGoogle(repo),
    sendPasswordReset: SendPasswordReset(repo),
    sendEmailVerification: SendEmailVerification(repo),
    signOut: SignOut(repo),
  );
});
