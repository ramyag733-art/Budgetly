import 'package:equatable/equatable.dart';

class MonthlyAnalytics extends Equatable {
  final String monthName; // e.g. "Jan", "Feb"
  final double income;
  final double expense;
  final double savings;

  const MonthlyAnalytics({
    required this.monthName,
    required this.income,
    required this.expense,
    required this.savings,
  });

  @override
  List<Object?> get props => [monthName, income, expense, savings];
}
