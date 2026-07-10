import '../entities/analytics_summary.dart';
import '../repositories/analytics_repository.dart';

class GetAnalyticsSummary {
  final AnalyticsRepository _repository;
  const GetAnalyticsSummary(this._repository);

  Stream<AnalyticsSummary> call({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) {
    return _repository.watchSummary(userId, start, end);
  }
}
