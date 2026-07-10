import 'package:equatable/equatable.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';

class TransactionListState extends Equatable {
  final bool isLoading;
  final List<Transaction> transactions;
  final String searchQuery;
  final String? categoryIdFilter;
  final String? typeFilter; // 'income' | 'expense' | null
  final DateTime? startDate;
  final DateTime? endDate;
  final String? errorMessage;

  const TransactionListState({
    required this.isLoading,
    required this.transactions,
    required this.searchQuery,
    this.categoryIdFilter,
    this.typeFilter,
    this.startDate,
    this.endDate,
    this.errorMessage,
  });

  factory TransactionListState.initial() {
    return const TransactionListState(
      isLoading: true,
      transactions: [],
      searchQuery: '',
      categoryIdFilter: null,
      typeFilter: null,
      startDate: null,
      endDate: null,
      errorMessage: null,
    );
  }

  TransactionListState copyWith({
    bool? isLoading,
    List<Transaction>? transactions,
    String? searchQuery,
    String? categoryIdFilter,
    String? typeFilter,
    DateTime? startDate,
    DateTime? endDate,
    String? errorMessage,
  }) {
    return TransactionListState(
      isLoading: isLoading ?? this.isLoading,
      transactions: transactions ?? this.transactions,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryIdFilter: categoryIdFilter ?? this.categoryIdFilter,
      typeFilter: typeFilter ?? this.typeFilter,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    transactions,
    searchQuery,
    categoryIdFilter,
    typeFilter,
    startDate,
    endDate,
    errorMessage,
  ];
}
