import '../entities/budget.dart';
import '../repositories/budgets_repository.dart';

/// Watches all non-deleted budgets for a user in a given month/year.
///
/// This is a thin wrapper over [BudgetsRepository.watchAll] so the
/// presentation layer never imports the repository directly.
class WatchBudgets {
  final BudgetsRepository _repository;
  const WatchBudgets(this._repository);

  Stream<List<Budget>> call(String userId, int month, int year) {
    return _repository.watchAll(userId, month, year);
  }
}
