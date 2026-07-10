import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/add_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/delete_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budgets_with_progress.dart';
import 'package:budgetly/features/budgets/presentation/providers/budgets_providers.dart';
import 'budget_list_state.dart';

class BudgetListViewModel extends StateNotifier<BudgetListState> {
  final Ref _ref;
  final WatchBudgetsWithProgress _watchBudgetsWithProgress;
  final DeleteBudget _deleteBudget;
  final AddBudget _addBudget;

  StreamSubscription<List<BudgetProgressItem>>? _budgetsSub;
  String? _currentUserId;

  BudgetListViewModel({
    required Ref ref,
    required WatchBudgetsWithProgress watchBudgetsWithProgress,
    required DeleteBudget deleteBudget,
    required AddBudget addBudget,
  }) : _ref = ref,
       _watchBudgetsWithProgress = watchBudgetsWithProgress,
       _deleteBudget = deleteBudget,
       _addBudget = addBudget,
       super(BudgetListState.initial()) {
    _listenToAuth();
  }

  void _listenToAuth() {
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      next.when(
        loading: () => state = state.copyWith(isLoading: true),
        authenticated: (user) {
          _currentUserId = user.uid;
          _initForUserAndPeriod();
        },
        unauthenticated: () {
          _cancelSubscription();
          _currentUserId = null;
          state = BudgetListState.initial();
        },
        error: (err, _) {
          _cancelSubscription();
          _currentUserId = null;
          state = state.copyWith(
            isLoading: false,
            errorMessage: err.toString(),
          );
        },
      );
    }, fireImmediately: true);
  }

  void _initForUserAndPeriod() {
    final userId = _currentUserId;
    if (userId == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    _cancelSubscription();

    _budgetsSub =
        _watchBudgetsWithProgress(
          userId,
          state.selectedMonth,
          state.selectedYear,
        ).listen(
          (items) {
            state = state.copyWith(budgetItems: items, isLoading: false);
          },
          onError: (err) {
            state = state.copyWith(
              errorMessage: err.toString(),
              isLoading: false,
            );
          },
        );
  }

  void nextMonth() {
    int m = state.selectedMonth + 1;
    int y = state.selectedYear;
    if (m > 12) {
      m = 1;
      y += 1;
    }
    state = state.copyWith(selectedMonth: m, selectedYear: y);
    _initForUserAndPeriod();
  }

  void previousMonth() {
    int m = state.selectedMonth - 1;
    int y = state.selectedYear;
    if (m < 1) {
      m = 12;
      y -= 1;
    }
    state = state.copyWith(selectedMonth: m, selectedYear: y);
    _initForUserAndPeriod();
  }

  Future<void> removeBudget(String budgetId) async {
    final item = state.budgetItems
        .where((i) => i.budget.id == budgetId)
        .firstOrNull;
    if (item == null) return;

    final result = await _deleteBudget(budgetId);
    result.fold(
      (failure) => state = state.copyWith(errorMessage: failure.message),
      (_) => state = state.copyWith(lastDeleted: item.budget),
    );
  }

  Future<void> undoDelete() async {
    final budget = state.lastDeleted;
    if (budget == null) return;
    state = state.copyWith(clearLastDeleted: true);

    final restored = budget.copyWith(
      isDeleted: false,
      updatedAt: DateTime.now(),
      pendingSync: true,
    );

    final result = await _addBudget(restored);
    result.fold(
      (failure) => state = state.copyWith(errorMessage: failure.message),
      (_) {},
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void _cancelSubscription() {
    _budgetsSub?.cancel();
    _budgetsSub = null;
  }

  @override
  void dispose() {
    _cancelSubscription();
    super.dispose();
  }
}

final budgetListViewModelProvider =
    StateNotifierProvider<BudgetListViewModel, BudgetListState>((ref) {
      return BudgetListViewModel(
        ref: ref,
        watchBudgetsWithProgress: ref.watch(watchBudgetsWithProgressProvider),
        deleteBudget: ref.watch(deleteBudgetProvider),
        addBudget: ref.watch(addBudgetProvider),
      );
    });
