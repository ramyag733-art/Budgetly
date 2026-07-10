import 'dart:async';
import '../entities/cash_flow_summary.dart';
import '../entities/expense_by_category.dart';
import '../entities/income_expense_trend.dart';
import '../repositories/analytics_repository.dart';

class WatchCashFlowSummary {
  final AnalyticsRepository _repository;
  const WatchCashFlowSummary(this._repository);

  Stream<CashFlowSummary> call({
    required String userId,
    required DateTime start,
    required DateTime end,
  }) {
    final controller = StreamController<CashFlowSummary>();
    StreamSubscription? sub1;
    StreamSubscription? sub2;

    List<IncomeExpenseTrend>? latestTrend;
    List<ExpenseByCategory>? latestCategory;

    void update() {
      if (latestTrend != null && latestCategory != null) {
        controller.add(
          CashFlowSummary(trend: latestTrend!, byCategory: latestCategory!),
        );
      }
    }

    sub1 = _repository.watchIncomeExpenseTrend(userId, start, end).listen((
      val,
    ) {
      latestTrend = val;
      update();
    }, onError: controller.addError);

    sub2 = _repository.watchExpenseByCategory(userId, start, end).listen((val) {
      latestCategory = val;
      update();
    }, onError: controller.addError);

    controller.onCancel = () {
      sub1?.cancel();
      sub2?.cancel();
    };

    return controller.stream;
  }
}
