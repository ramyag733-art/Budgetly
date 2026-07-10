import 'package:equatable/equatable.dart';
import 'package:budgetly/features/budgets/domain/entities/budget_progress.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/shared/widgets/sync_indicator.dart';

class DashboardState extends Equatable {
  final bool isLoading;
  final double balance;
  final List<Transaction> recentTransactions;
  final BudgetProgress? budgetProgress;
  final SyncStatus syncStatus;
  final String? errorMessage;

  const DashboardState({
    required this.isLoading,
    required this.balance,
    required this.recentTransactions,
    this.budgetProgress,
    required this.syncStatus,
    this.errorMessage,
  });

  factory DashboardState.initial() {
    return const DashboardState(
      isLoading: true,
      balance: 0.0,
      recentTransactions: [],
      budgetProgress: null,
      syncStatus: SyncStatus.synced,
      errorMessage: null,
    );
  }

  DashboardState copyWith({
    bool? isLoading,
    double? balance,
    List<Transaction>? recentTransactions,
    BudgetProgress? budgetProgress,
    SyncStatus? syncStatus,
    String? errorMessage,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      balance: balance ?? this.balance,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      budgetProgress: budgetProgress ?? this.budgetProgress,
      syncStatus: syncStatus ?? this.syncStatus,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    balance,
    recentTransactions,
    budgetProgress,
    syncStatus,
    errorMessage,
  ];
}
