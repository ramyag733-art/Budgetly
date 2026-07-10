import 'package:equatable/equatable.dart';
import 'expense_by_category.dart';
import 'income_expense_trend.dart';

class CashFlowSummary extends Equatable {
  final List<IncomeExpenseTrend> trend;
  final List<ExpenseByCategory> byCategory;

  const CashFlowSummary({required this.trend, required this.byCategory});

  @override
  List<Object?> get props => [trend, byCategory];
}
