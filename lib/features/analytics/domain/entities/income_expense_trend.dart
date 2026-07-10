import 'package:equatable/equatable.dart';

class IncomeExpenseTrend extends Equatable {
  final DateTime date;
  final double income;
  final double expense;

  const IncomeExpenseTrend({
    required this.date,
    required this.income,
    required this.expense,
  });

  @override
  List<Object?> get props => [date, income, expense];
}
