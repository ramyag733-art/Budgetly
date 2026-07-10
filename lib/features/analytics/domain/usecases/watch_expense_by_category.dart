import '../entities/expense_by_category.dart';
import '../repositories/analytics_repository.dart';

class WatchExpenseByCategory {
  final AnalyticsRepository _repository;
  const WatchExpenseByCategory(this._repository);

  Stream<List<ExpenseByCategory>> call({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) {
    return _repository.watchExpenseByCategory(userId, start, end);
  }
}
