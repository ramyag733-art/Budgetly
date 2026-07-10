import 'package:equatable/equatable.dart';

class BudgetProgress extends Equatable {
  final double limitAmount;
  final double spentAmount;
  final double progressPercent;

  const BudgetProgress({
    required this.limitAmount,
    required this.spentAmount,
    required this.progressPercent,
  });

  @override
  List<Object?> get props => [limitAmount, spentAmount, progressPercent];
}
