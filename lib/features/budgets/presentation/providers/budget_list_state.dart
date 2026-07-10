import 'package:equatable/equatable.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budgets_with_progress.dart';

class BudgetListState extends Equatable {
  final bool isLoading;
  final List<BudgetProgressItem> budgetItems;
  final int selectedMonth;
  final int selectedYear;
  final String? errorMessage;
  final Budget? lastDeleted;

  const BudgetListState({
    required this.isLoading,
    required this.budgetItems,
    required this.selectedMonth,
    required this.selectedYear,
    this.errorMessage,
    this.lastDeleted,
  });

  factory BudgetListState.initial() {
    final now = DateTime.now();
    return BudgetListState(
      isLoading: true,
      budgetItems: const [],
      selectedMonth: now.month,
      selectedYear: now.year,
      errorMessage: null,
      lastDeleted: null,
    );
  }

  BudgetListState copyWith({
    bool? isLoading,
    List<BudgetProgressItem>? budgetItems,
    int? selectedMonth,
    int? selectedYear,
    String? errorMessage,
    bool clearError = false,
    bool clearLastDeleted = false,
    Budget? lastDeleted,
  }) {
    return BudgetListState(
      isLoading: isLoading ?? this.isLoading,
      budgetItems: budgetItems ?? this.budgetItems,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      lastDeleted: clearLastDeleted ? null : lastDeleted ?? this.lastDeleted,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    budgetItems,
    selectedMonth,
    selectedYear,
    errorMessage,
    lastDeleted,
  ];
}
