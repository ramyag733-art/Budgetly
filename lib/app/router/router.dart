// lib/app/router/router.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:budgetly/app/navigation/main_nav_shell.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/authentication/presentation/screens/email_verification_screen.dart';
import 'package:budgetly/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:budgetly/features/authentication/presentation/screens/guest_upgrade_screen.dart';
import 'package:budgetly/features/authentication/presentation/screens/sign_in_screen.dart';
import 'package:budgetly/features/authentication/presentation/screens/sign_up_screen.dart';
import 'package:budgetly/features/authentication/presentation/screens/splash_screen.dart';
import 'package:budgetly/features/analytics/presentation/screens/analytics_overview_screen.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart';
import 'package:budgetly/features/budgets/presentation/screens/budget_form_screen.dart';
import 'package:budgetly/features/budgets/presentation/screens/budget_list_screen.dart';
import 'package:budgetly/features/budgets/presentation/screens/budget_overview_screen.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/presentation/screens/category_form_screen.dart';
import 'package:budgetly/features/categories/presentation/screens/category_list_screen.dart';
import 'package:budgetly/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:budgetly/features/settings/presentation/screens/settings_screen.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:budgetly/features/transactions/presentation/screens/transaction_list_screen.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/presentation/screens/goal_contribution_screen.dart';
import 'package:budgetly/features/goals/presentation/screens/goal_form_screen.dart';
import 'package:budgetly/features/goals/presentation/screens/goal_list_screen.dart';
import 'package:budgetly/features/goals/presentation/screens/goal_overview_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// GoRouterRefreshStream
// ─────────────────────────────────────────────────────────────────────────────

/// Bridges an [AuthNotifier]'s state stream to a GoRouter [Listenable].
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Route name constants
// ─────────────────────────────────────────────────────────────────────────────

abstract class AppRoute {
  // Auth / utility
  static const splash = 'splash';
  static const onboarding = 'onboarding';
  static const signIn = 'signIn';
  static const signUp = 'signUp';
  static const forgotPassword = 'forgotPassword';
  static const emailVerification = 'emailVerification';
  static const guestUpgrade = 'guestUpgrade';

  // Shell branches (root of each tab)
  static const home = 'home';
  static const transactions = 'transactions';
  static const budgets = 'budgets';
  static const analytics = 'analytics';
  static const settings = 'settings';

  // Sub-routes
  static const addTransaction = 'addTransaction';
  static const editTransaction = 'editTransaction';
  static const categories = 'categories';
  static const addCategory = 'addCategory';
  static const editCategory = 'editCategory';
  static const budgetList = 'budgetList';
  static const addBudget = 'addBudget';
  static const editBudget = 'editBudget';

  static const goals = 'goals';
  static const goalList = 'goalList';
  static const addGoal = 'addGoal';
  static const editGoal = 'editGoal';
  static const addGoalContribution = 'addGoalContribution';
}

// ─────────────────────────────────────────────────────────────────────────────
// Router provider
// ─────────────────────────────────────────────────────────────────────────────

/// Global provider for the application [GoRouter].
final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authStateProvider.notifier);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authNotifier.stream),

    // ── Auth redirect guard ────────────────────────────────────────────────
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final loc = state.matchedLocation;

      final isAuthRoute = loc.startsWith('/auth');
      final isSplash = loc == '/splash';

      return authState.when(
        loading: () => isSplash ? null : '/splash',
        authenticated: (user) {
          if (isAuthRoute || isSplash) {
            if (!user.isEmailVerified && !user.isAnonymous) {
              return '/auth/email-verification';
            }
            return '/home';
          }
          if (loc == '/auth/email-verification' && user.isEmailVerified) {
            return '/home';
          }
          return null;
        },
        unauthenticated: () => isAuthRoute ? null : '/auth/sign-in',
        error: (_, __) => isAuthRoute ? null : '/auth/sign-in',
      );
    },

    routes: [
      // ── Splash ────────────────────────────────────────────────────────────
      GoRoute(
        path: '/splash',
        name: AppRoute.splash,
        builder: (_, __) => const SplashScreen(),
      ),

      // ── Onboarding (future) ───────────────────────────────────────────────
      GoRoute(
        path: '/onboarding',
        name: AppRoute.onboarding,
        builder: (_, __) => const Scaffold(
          body: Center(child: Text('Onboarding — coming soon')),
        ),
      ),

      // ── Auth routes ───────────────────────────────────────────────────────
      GoRoute(
        path: '/auth/sign-in',
        name: AppRoute.signIn,
        builder: (_, __) => const SignInScreen(),
      ),
      GoRoute(
        path: '/auth/sign-up',
        name: AppRoute.signUp,
        builder: (_, __) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: AppRoute.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/auth/email-verification',
        name: AppRoute.emailVerification,
        builder: (_, __) => const EmailVerificationScreen(),
      ),
      GoRoute(
        path: '/auth/guest-upgrade',
        name: AppRoute.guestUpgrade,
        builder: (_, __) => const GuestUpgradeScreen(),
      ),
      GoRoute(
        path: '/transactions/add',
        name: AppRoute.addTransaction,
        builder: (_, __) => const TransactionFormScreen(),
      ),
      GoRoute(
        path: '/transactions/edit',
        name: AppRoute.editTransaction,
        builder: (_, state) {
          final tx = state.extra as Transaction?;
          return TransactionFormScreen(existingTransaction: tx);
        },
      ),
      GoRoute(
        path: '/categories/add',
        name: AppRoute.addCategory,
        builder: (_, state) {
          final initialType = state.uri.queryParameters['type'];
          return CategoryFormScreen(initialType: initialType);
        },
      ),
      GoRoute(
        path: '/categories/edit',
        name: AppRoute.editCategory,
        builder: (_, state) {
          final cat = state.extra as Category?;
          return CategoryFormScreen(existingCategory: cat);
        },
      ),

      // ── Main shell (bottom nav) ───────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainNavShell(navigationShell: navigationShell),
        branches: [
          // ── Branch 0: Home / Dashboard ────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: AppRoute.home,
                builder: (_, __) => const DashboardScreen(),
              ),
            ],
          ),

          // ── Branch 1: Transactions ─────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                name: AppRoute.transactions,
                builder: (_, __) => const TransactionListScreen(),
              ),
            ],
          ),

          // ── Branch 2: Budgets & Goals ──────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/budgets',
                name: AppRoute.budgets,
                builder: (_, __) => const BudgetOverviewScreen(),
                routes: [
                  GoRoute(
                    path: 'list',
                    name: AppRoute.budgetList,
                    builder: (_, __) => const BudgetListScreen(),
                  ),
                  GoRoute(
                    path: 'add',
                    name: AppRoute.addBudget,
                    builder: (_, __) => const BudgetFormScreen(),
                  ),
                  GoRoute(
                    path: 'edit',
                    name: AppRoute.editBudget,
                    builder: (_, state) {
                      final bgt = state.extra as Budget?;
                      return BudgetFormScreen(existingBudget: bgt);
                    },
                  ),
                  GoRoute(
                    path: 'goals',
                    name: AppRoute.goals,
                    builder: (_, __) => const GoalOverviewScreen(),
                    routes: [
                      GoRoute(
                        path: 'list',
                        name: AppRoute.goalList,
                        builder: (_, __) => const GoalListScreen(),
                      ),
                      GoRoute(
                        path: 'add',
                        name: AppRoute.addGoal,
                        builder: (_, __) => const GoalFormScreen(),
                      ),
                      GoRoute(
                        path: 'edit',
                        name: AppRoute.editGoal,
                        builder: (_, state) {
                          final goal = state.extra as Goal?;
                          return GoalFormScreen(existingGoal: goal);
                        },
                      ),
                      GoRoute(
                        path: 'contribution',
                        name: AppRoute.addGoalContribution,
                        builder: (_, state) {
                          final goalId = state.extra as String;
                          return GoalContributionScreen(goalId: goalId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // ── Branch 3: Analytics ────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                name: AppRoute.analytics,
                builder: (_, __) => const AnalyticsOverviewScreen(),
              ),
            ],
          ),

          // ── Branch 4: Settings ─────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: AppRoute.settings,
                builder: (_, __) => const SettingsScreen(),
                routes: [
                  // Categories is accessible from Settings tab
                  GoRoute(
                    path: 'categories',
                    name: AppRoute.categories,
                    builder: (_, __) => const CategoryListScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
