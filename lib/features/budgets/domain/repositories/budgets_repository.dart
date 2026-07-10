import 'package:dartz/dartz.dart';
import '../entities/budget.dart';
import '../failures/budget_failure.dart';

/// Contract for all budget persistence operations.
///
/// All mutating operations return [Either<BudgetFailure, void>] so callers
/// can handle failures without exceptions. [watchAll] and [watchByCategory]
/// are streams so the UI reacts to database changes in real time.
abstract class BudgetsRepository {
  /// Watches all non-deleted budgets for a user in a given month/year.
  Stream<List<Budget>> watchAll(String userId, int month, int year);

  /// Watches the single budget for a specific category (or the overall budget
  /// when [categoryId] is null) in a given month/year.
  Stream<Budget?> watchByCategory(
    String userId,
    String? categoryId,
    int month,
    int year,
  );

  /// Upserts a budget record (insert or replace on id conflict).
  Future<Either<BudgetFailure, void>> setBudget(Budget budget);

  /// Soft-deletes a budget by setting [isDeleted = true].
  Future<Either<BudgetFailure, void>> deleteBudget(String budgetId);
}
