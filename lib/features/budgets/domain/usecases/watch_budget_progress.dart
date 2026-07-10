import 'dart:async';
import 'package:budgetly/features/budgets/domain/entities/budget_progress.dart';
import 'package:budgetly/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';
import '../entities/budget.dart';

/// Emits a live [BudgetProgress] stream for a given month/year.
///
/// When [categoryId] is null it computes the **overall** budget progress
/// (sum of all budgets vs. total monthly expenses). When [categoryId] is
/// provided it computes progress only for that category.
///
/// Uses two parallel subscriptions — one on budgets, one on transactions —
/// and merges them reactively using a [StreamController].
class WatchBudgetProgress {
  final BudgetsRepository budgetsRepository;
  final TransactionsRepository transactionsRepository;

  WatchBudgetProgress(this.budgetsRepository, this.transactionsRepository);

  /// Watches overall monthly budget progress (all categories combined).
  Stream<BudgetProgress> call(String userId, int month, int year) {
    final controller = StreamController<BudgetProgress>();

    double? lastExpenses;
    List<Budget>? lastBudgets;

    void emit() {
      if (lastExpenses != null && lastBudgets != null) {
        final total = lastBudgets!.fold<double>(0, (sum, b) => sum + b.amount);
        final spent = lastExpenses!;
        final percent = total > 0 ? (spent / total) : 0.0;
        controller.add(
          BudgetProgress(
            limitAmount: total,
            spentAmount: spent,
            progressPercent: percent,
          ),
        );
      }
    }

    final budgetsSub = budgetsRepository.watchAll(userId, month, year).listen((
      budgets,
    ) {
      lastBudgets = budgets;
      emit();
    }, onError: controller.addError);

    final expensesSub = transactionsRepository
        .watchMonthlyExpenses(userId, month, year)
        .listen((expenses) {
          lastExpenses = expenses;
          emit();
        }, onError: controller.addError);

    controller.onCancel = () {
      budgetsSub.cancel();
      expensesSub.cancel();
    };

    return controller.stream;
  }
}
