import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/categories/domain/repositories/categories_repository.dart';
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart'
    as domain_tx;
import 'package:budgetly/features/transactions/presentation/providers/transactions_providers.dart';
import 'package:budgetly/features/budgets/domain/entities/budget_progress.dart';
import 'package:budgetly/features/budgets/presentation/providers/budgets_providers.dart';
import 'dart:async';
import 'dashboard_state.dart';

class DashboardViewModel extends StateNotifier<DashboardState> {
  final Ref _ref;
  final CategoriesRepository _categoriesRepository;

  StreamSubscription<double>? _balanceSub;
  StreamSubscription<List<domain_tx.Transaction>>? _transactionsSub;
  StreamSubscription<BudgetProgress>? _budgetSub;

  DashboardViewModel(this._ref, this._categoriesRepository)
    : super(DashboardState.initial()) {
    _listenToAuth();
  }

  void _listenToAuth() {
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      next.when(
        loading: () {
          state = state.copyWith(isLoading: true);
        },
        authenticated: (user) {
          _initForUser(user.uid);
        },
        unauthenticated: () {
          _cancelSubscriptions();
          state = DashboardState.initial();
        },
        error: (err, _) {
          _cancelSubscriptions();
          state = state.copyWith(
            isLoading: false,
            errorMessage: err.toString(),
          );
        },
      );
    }, fireImmediately: true);
  }

  Future<void> _initForUser(String userId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final isEmpty = await _categoriesRepository.isEmpty();
      if (isEmpty) {
        await _categoriesRepository.seedDefaultCategories(userId);
      }

      _cancelSubscriptions();

      final now = DateTime.now();

      final watchBalance = _ref.read(watchBalanceProvider);
      _balanceSub = watchBalance(userId).listen(
        (balance) {
          state = state.copyWith(balance: balance, isLoading: false);
        },
        onError: (Object err) {
          state = state.copyWith(
            errorMessage: err.toString(),
            isLoading: false,
          );
        },
      );

      final watchRecent = _ref.read(watchRecentTransactionsProvider);
      _transactionsSub = watchRecent(userId).listen(
        (txs) {
          state = state.copyWith(recentTransactions: txs, isLoading: false);
        },
        onError: (Object err) {
          state = state.copyWith(
            errorMessage: err.toString(),
            isLoading: false,
          );
        },
      );

      final watchBudget = _ref.read(watchBudgetProgressProvider);
      _budgetSub = watchBudget(userId, now.month, now.year).listen(
        (progress) {
          state = state.copyWith(budgetProgress: progress, isLoading: false);
        },
        onError: (Object err) {
          state = state.copyWith(
            errorMessage: err.toString(),
            isLoading: false,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isLoading: false);
    }
  }

  void _cancelSubscriptions() {
    _balanceSub?.cancel();
    _transactionsSub?.cancel();
    _budgetSub?.cancel();
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}

final dashboardViewModelProvider =
    StateNotifierProvider<DashboardViewModel, DashboardState>((ref) {
      final categoriesRepo = ref.watch(categoriesRepositoryProvider);
      return DashboardViewModel(ref, categoriesRepo);
    });
