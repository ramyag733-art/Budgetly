import 'package:equatable/equatable.dart';
import 'package:budgetly/features/analytics/domain/entities/analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/entities/expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/entities/monthly_analytics.dart';
import 'package:budgetly/features/analytics/domain/entities/cash_flow_summary.dart';

enum AnalyticsPeriodFilter {
  today,
  thisWeek,
  thisMonth,
  lastMonth,
  last3Months,
  last6Months,
  thisYear,
  custom,
}

class AnalyticsState extends Equatable {
  final AnalyticsPeriodFilter selectedFilter;
  final DateTime startDate;
  final DateTime endDate;
  final AnalyticsSummary? summary;
  final List<ExpenseByCategory> expenseByCategory;
  final CashFlowSummary? cashFlow;
  final List<MonthlyAnalytics> monthlyTrend;
  final bool isLoading;
  final String? errorMessage;

  const AnalyticsState({
    required this.selectedFilter,
    required this.startDate,
    required this.endDate,
    this.summary,
    required this.expenseByCategory,
    this.cashFlow,
    required this.monthlyTrend,
    required this.isLoading,
    this.errorMessage,
  });

  factory AnalyticsState.initial() {
    final now = DateTime.now();
    // Default to this month
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    return AnalyticsState(
      selectedFilter: AnalyticsPeriodFilter.thisMonth,
      startDate: start,
      endDate: end,
      summary: null,
      expenseByCategory: const [],
      cashFlow: null,
      monthlyTrend: const [],
      isLoading: true,
      errorMessage: null,
    );
  }

  AnalyticsState copyWith({
    AnalyticsPeriodFilter? selectedFilter,
    DateTime? startDate,
    DateTime? endDate,
    AnalyticsSummary? summary,
    bool clearSummary = false,
    List<ExpenseByCategory>? expenseByCategory,
    CashFlowSummary? cashFlow,
    bool clearCashFlow = false,
    List<MonthlyAnalytics>? monthlyTrend,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AnalyticsState(
      selectedFilter: selectedFilter ?? this.selectedFilter,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      summary: clearSummary ? null : summary ?? this.summary,
      expenseByCategory: expenseByCategory ?? this.expenseByCategory,
      cashFlow: clearCashFlow ? null : cashFlow ?? this.cashFlow,
      monthlyTrend: monthlyTrend ?? this.monthlyTrend,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    selectedFilter,
    startDate,
    endDate,
    summary,
    expenseByCategory,
    cashFlow,
    monthlyTrend,
    isLoading,
    errorMessage,
  ];
}
