import '../entities/analytics_summary.dart';
import '../entities/expense_by_category.dart';
import '../entities/income_expense_trend.dart';
import '../entities/monthly_analytics.dart';

abstract class AnalyticsRepository {
  /// Watches overall totals and metrics within a date period.
  Stream<AnalyticsSummary> watchSummary(
    String userId,
    DateTime start,
    DateTime end,
  );

  /// Watches expense values grouped by category.
  Stream<List<ExpenseByCategory>> watchExpenseByCategory(
    String userId,
    DateTime start,
    DateTime end,
  );

  /// Watches transaction cash flow timeline trends.
  Stream<List<IncomeExpenseTrend>> watchIncomeExpenseTrend(
    String userId,
    DateTime start,
    DateTime end,
  );

  /// Watches transaction aggregates grouped by month name.
  Stream<List<MonthlyAnalytics>> watchMonthlyAnalytics(
    String userId,
    DateTime start,
    DateTime end,
  );
}
