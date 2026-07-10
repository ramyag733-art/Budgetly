import 'package:dartz/dartz.dart';
import '../failures/budget_failure.dart';
import '../repositories/budgets_repository.dart';

/// Soft-deletes a budget by its [budgetId].
///
/// Sets [isDeleted = true] and records [deletedAt] in the data layer;
/// the record is never permanently removed to support offline-first sync.
class DeleteBudget {
  final BudgetsRepository _repository;
  const DeleteBudget(this._repository);

  Future<Either<BudgetFailure, void>> call(String budgetId) async {
    if (budgetId.trim().isEmpty) {
      return const Left(BudgetValidationFailure('Budget id cannot be empty.'));
    }
    return _repository.deleteBudget(budgetId);
  }
}
