import 'package:dartz/dartz.dart';
import '../entities/budget.dart';
import '../failures/budget_failure.dart';
import '../repositories/budgets_repository.dart';

/// Validates and persists a new [Budget].
///
/// Validation rules:
/// - [amount] must be > 0
/// - [userId] must not be empty
/// - [periodMonth] must be 1–12
/// - [periodYear] must be ≥ 2000
class AddBudget {
  final BudgetsRepository _repository;
  const AddBudget(this._repository);

  Future<Either<BudgetFailure, void>> call(Budget budget) async {
    if (budget.userId.trim().isEmpty) {
      return const Left(BudgetValidationFailure('User is not authenticated.'));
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
