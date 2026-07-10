import 'package:equatable/equatable.dart';

class AnalyticsSummary extends Equatable {
  final double totalIncome;
  final double totalExpense;
  final double savings;
  final double netBalance;
  final String? highestSpendingCategory;
  final String? highestIncomeCategory;

  const AnalyticsSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.savings,
    required this.netBalance,
    this.highestSpendingCategory,
    this.highestIncomeCategory,
  });

  @override
  List<Object?> get props => [
    totalIncome,
    totalExpense,
    savings,
    netBalance,
    highestSpendingCategory,
    highestIncomeCategory,
  ];
}
