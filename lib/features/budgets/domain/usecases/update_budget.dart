import 'package:dartz/dartz.dart';
import '../entities/budget.dart';
import '../failures/budget_failure.dart';
import '../repositories/budgets_repository.dart';

/// Validates and updates an existing [Budget].
///
/// Applies the same validation rules as [AddBudget].
class UpdateBudget {
  final BudgetsRepository _repository;
  const UpdateBudget(this._repository);

  Future<Either<BudgetFailure, void>> call(Budget budget) async {
    if (budget.id.trim().isEmpty) {
      return const Left(BudgetValidationFailure('Budget id cannot be empty.'));
    }
    if (budget.amount <= 0) {
      return const Left(
        BudgetValidationFailure('Budget amount must be greater than zero.'),
      );
    }
    if (budget.periodMonth < 1 || budget.periodMonth > 12) {
      return const Left(
        BudgetValidationFailure('Period month must be between 1 and 12.'),
      );
    }
    if (budget.periodYear < 2000) {
      return const Left(BudgetValidationFailure('Period year is invalid.'));
    }
    return _repository.setBudget(budget);
  }
}
