import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/add_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/update_budget.dart';
import 'package:budgetly/features/budgets/presentation/providers/budget_list_view_model.dart';
import 'package:budgetly/features/budgets/presentation/providers/budgets_providers.dart';
import 'budget_form_state.dart';

class BudgetFormViewModel extends StateNotifier<BudgetFormState> {
  final Ref _ref;
  final AddBudget _addBudget;
  final UpdateBudget _updateBudget;
  final Budget? _existingBudget;
  final Uuid _uuid = const Uuid();

  BudgetFormViewModel({
    required Ref ref,
    required AddBudget addBudget,
    required UpdateBudget updateBudget,
    Budget? existingBudget,
    required int defaultMonth,
    required int defaultYear,
  }) : _ref = ref,
       _addBudget = addBudget,
       _updateBudget = updateBudget,
       _existingBudget = existingBudget,
       super(
         existingBudget == null
             ? BudgetFormState.initial(defaultMonth, defaultYear)
             : BudgetFormState(
                 amount: existingBudget.amount.toString(),
                 categoryId: existingBudget.categoryId,
                 periodMonth: existingBudget.periodMonth,
                 periodYear: existingBudget.periodYear,
                 isSaving: false,
                 errorMessage: null,
                 success: false,
               ),
       );

  void updateAmount(String value) {
    state = state.copyWith(amount: value);
  }

  void updateCategory(String? categoryId) {
    if (categoryId == null) {
      state = state.copyWith(setNullCategory: true);
    } else {
      state = state.copyWith(categoryId: categoryId);
    }
  }

  void updatePeriod(int month, int year) {
    state = state.copyWith(periodMonth: month, periodYear: year);
  }

  Future<void> save() async {
    state = state.copyWith(isSaving: true, clearError: true, success: false);

    final double? parsedAmount = double.tryParse(state.amount);
    if (parsedAmount == null || parsedAmount <= 0) {
      state = state.copyWith(
        errorMessage: 'Please enter a valid amount greater than zero.',
        isSaving: false,
      );
      return;
    }

    final authState = _ref.read(authStateProvider);
    final String? userId = authState.when(
      loading: () => null,
      authenticated: (user) => user.uid,
      unauthenticated: () => null,
      error: (_, __) => null,
    );

    if (userId == null) {
      state = state.copyWith(
        errorMessage: 'User is not authenticated.',
        isSaving: false,
      );
      return;
    }

    final now = DateTime.now();

    if (_existingBudget != null) {
      final updated = _existingBudget!.copyWith(
        amount: parsedAmount,
        categoryId: state.categoryId,
        periodMonth: state.periodMonth,
        periodYear: state.periodYear,
        updatedAt: now,
        pendingSync: true,
      );
      final result = await _updateBudget(updated);
      result.fold(
        (failure) => state = state.copyWith(
          errorMessage: failure.message,
          isSaving: false,
        ),
        (_) => state = state.copyWith(isSaving: false, success: true),
      );
    } else {
      final newBudget = Budget(
        id: _uuid.v4(),
        userId: userId,
        categoryId: state.categoryId,
        amount: parsedAmount,
        periodMonth: state.periodMonth,
        periodYear: state.periodYear,
        updatedAt: now,
        pendingSync: true,
      );
      final result = await _addBudget(newBudget);
      result.fold(
        (failure) => state = state.copyWith(
          errorMessage: failure.message,
          isSaving: false,
        ),
        (_) => state = state.copyWith(isSaving: false, success: true),
      );
    }
  }
}

final budgetFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<BudgetFormViewModel, BudgetFormState, Budget?>((ref, existing) {
      final listState = ref.read(budgetListViewModelProvider);
      return BudgetFormViewModel(
        ref: ref,
        addBudget: ref.watch(addBudgetProvider),
        updateBudget: ref.watch(updateBudgetProvider),
        existingBudget: existing,
        defaultMonth: listState.selectedMonth,
        defaultYear: listState.selectedYear,
      );
    });
