import 'package:equatable/equatable.dart';

class TransactionFormState extends Equatable {
  final String amountInput;
  final String type;
  final String? categoryId;
  final String? notes;
  final DateTime transactionDate;
  final bool isSaving;
  final String? errorMessage;
  final bool success;

  const TransactionFormState({
    required this.amountInput,
    required this.type,
    this.categoryId,
    this.notes,
    required this.transactionDate,
    required this.isSaving,
    this.errorMessage,
    required this.success,
  });

  factory TransactionFormState.initial() {
    return TransactionFormState(
      amountInput: '',
      type: 'expense',
      categoryId: null,
      notes: null,
      transactionDate: DateTime.now(),
      isSaving: false,
      errorMessage: null,
      success: false,
    );
  }

  TransactionFormState copyWith({
    String? amountInput,
    String? type,
    String? categoryId,
    String? notes,
    DateTime? transactionDate,
    bool? isSaving,
    String? errorMessage,
    bool? success,
  }) {
    return TransactionFormState(
      amountInput: amountInput ?? this.amountInput,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      notes: notes ?? this.notes,
      transactionDate: transactionDate ?? this.transactionDate,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage ?? this.errorMessage,
      success: success ?? this.success,
    );
  }

  @override
  List<Object?> get props => [
    amountInput,
    type,
    categoryId,
    notes,
    transactionDate,
    isSaving,
    errorMessage,
    success,
  ];
}
