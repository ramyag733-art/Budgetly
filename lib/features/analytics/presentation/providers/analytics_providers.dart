import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/core/di/di.dart';
import 'package:budgetly/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:budgetly/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:budgetly/features/analytics/domain/usecases/get_analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_cash_flow_summary.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_income_expense_trend.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_monthly_analytics.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Repository Provider
// ─────────────────────────────────────────────────────────────────────────────

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return AnalyticsRepositoryImpl(db);
});

// ─────────────────────────────────────────────────────────────────────────────
// Use Case Providers
// ─────────────────────────────────────────────────────────────────────────────

final getAnalyticsSummaryProvider = Provider<GetAnalyticsSummary>((ref) {
  final repo = ref.watch(analyticsRepositoryProvider);
  return GetAnalyticsSummary(repo);
});

final watchExpenseByCategoryProvider = Provider<WatchExpenseByCategory>((ref) {
  final repo = ref.watch(analyticsRepositoryProvider);
  return WatchExpenseByCategory(repo);
});

final watchIncomeExpenseTrendProvider = Provider<WatchIncomeExpenseTrend>((
  ref,
) {
  final repo = ref.watch(analyticsRepositoryProvider);
  return WatchIncomeExpenseTrend(repo);
});

final watchMonthlyAnalyticsProvider = Provider<WatchMonthlyAnalytics>((ref) {
  final repo = ref.watch(analyticsRepositoryProvider);
  return WatchMonthlyAnalytics(repo);
});

final watchCashFlowSummaryProvider = Provider<WatchCashFlowSummary>((ref) {
  final repo = ref.watch(analyticsRepositoryProvider);
  return WatchCashFlowSummary(repo);
});
