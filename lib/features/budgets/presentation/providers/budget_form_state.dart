import 'package:equatable/equatable.dart';

class BudgetFormState extends Equatable {
  final String amount;
  final String? categoryId; // Null means overall budget
  final int periodMonth;
  final int periodYear;
  final bool isSaving;
  final String? errorMessage;
  final bool success;

  const BudgetFormState({
    required this.amount,
    this.categoryId,
    required this.periodMonth,
    required this.periodYear,
    required this.isSaving,
    this.errorMessage,
    required this.success,
  });

  factory BudgetFormState.initial(int month, int year) {
    return BudgetFormState(
      amount: '',
      categoryId: null,
      periodMonth: month,
      periodYear: year,
      isSaving: false,
      errorMessage: null,
      success: false,
    );
  }

  BudgetFormState copyWith({
    String? amount,
    String? categoryId,
    bool setNullCategory = false,
    int? periodMonth,
    int? periodYear,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
    bool? success,
  }) {
    return BudgetFormState(
      amount: amount ?? this.amount,
      categoryId: setNullCategory
          ? null
          : (categoryId == null && !setNullCategory)
          ? this.categoryId
          : categoryId,
      periodMonth: periodMonth ?? this.periodMonth,
      periodYear: periodYear ?? this.periodYear,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [
    amount,
    categoryId,
    periodMonth,
    periodYear,
    isSaving,
    errorMessage,
    success,
  ];
}
