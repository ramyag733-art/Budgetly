import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/core/di/di.dart';
import 'package:budgetly/features/budgets/data/repositories/budgets_repository_impl.dart';
import 'package:budgetly/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:budgetly/features/budgets/domain/usecases/add_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/delete_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/update_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budget_progress.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budgets.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budgets_with_progress.dart';
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'package:budgetly/features/transactions/presentation/providers/transactions_providers.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Repository
// ─────────────────────────────────────────────────────────────────────────────

final budgetsRepositoryProvider = Provider<BudgetsRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return BudgetsRepositoryImpl(database);
});

// ─────────────────────────────────────────────────────────────────────────────
// Use case providers
// ─────────────────────────────────────────────────────────────────────────────

final addBudgetProvider = Provider<AddBudget>((ref) {
  return AddBudget(ref.watch(budgetsRepositoryProvider));
});

final updateBudgetProvider = Provider<UpdateBudget>((ref) {
  return UpdateBudget(ref.watch(budgetsRepositoryProvider));
});

final deleteBudgetProvider = Provider<DeleteBudget>((ref) {
  return DeleteBudget(ref.watch(budgetsRepositoryProvider));
});

final watchBudgetsProvider = Provider<WatchBudgets>((ref) {
  return WatchBudgets(ref.watch(budgetsRepositoryProvider));
});

final watchBudgetProgressProvider = Provider<WatchBudgetProgress>((ref) {
  return WatchBudgetProgress(
    ref.watch(budgetsRepositoryProvider),
    ref.watch(transactionsRepositoryProvider),
  );
});

final watchBudgetsWithProgressProvider = Provider<WatchBudgetsWithProgress>((
  ref,
) {
  return WatchBudgetsWithProgress(
    budgetsRepository: ref.watch(budgetsRepositoryProvider),
    categoriesRepository: ref.watch(categoriesRepositoryProvider),
    transactionsRepository: ref.watch(transactionsRepositoryProvider),
  );
});
