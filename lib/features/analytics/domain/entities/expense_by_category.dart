import 'package:equatable/equatable.dart';

class ExpenseByCategory extends Equatable {
  final String categoryId;
  final String categoryName;
  final String categoryColor;
  final String categoryIcon;
  final double amount;
  final double percentage; // value between 0.0 and 1.0

  const ExpenseByCategory({
    required this.categoryId,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.amount,
    required this.percentage,
  });

  @override
  List<Object?> get props => [
    categoryId,
    categoryName,
    categoryColor,
    categoryIcon,
    amount,
    percentage,
  ];
}
