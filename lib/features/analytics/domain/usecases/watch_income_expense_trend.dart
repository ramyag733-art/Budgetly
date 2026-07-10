import '../entities/income_expense_trend.dart';
import '../repositories/analytics_repository.dart';

class WatchIncomeExpenseTrend {
  final AnalyticsRepository _repository;
  const WatchIncomeExpenseTrend(this._repository);

  Stream<List<IncomeExpenseTrend>> call({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) {
    return _repository.watchIncomeExpenseTrend(userId, start, end);
  }
}
