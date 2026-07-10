import '../entities/monthly_analytics.dart';
import '../repositories/analytics_repository.dart';

class WatchMonthlyAnalytics {
  final AnalyticsRepository _repository;
  const WatchMonthlyAnalytics(this._repository);

  Stream<List<MonthlyAnalytics>> call({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) {
    return _repository.watchMonthlyAnalytics(userId, start, end);
  }
}
