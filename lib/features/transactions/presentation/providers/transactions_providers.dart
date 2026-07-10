import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/core/di/di.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:budgetly/features/transactions/domain/usecases/add_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/filter_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/search_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/update_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/watch_balance.dart';
import 'package:budgetly/features/transactions/domain/usecases/watch_recent_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/watch_transactions.dart';

final transactionsRepositoryProvider = Provider<TransactionsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TransactionsRepositoryImpl(db);
});

final watchBalanceProvider = Provider<WatchBalance>((ref) {
  final repo = ref.watch(transactionsRepositoryProvider);
  return WatchBalance(repo);
});

final watchRecentTransactionsProvider = Provider<WatchRecentTransactions>((
  ref,
) {
  final repo = ref.watch(transactionsRepositoryProvider);
  return WatchRecentTransactions(repo);
});

final addTransactionProvider = Provider<AddTransaction>((ref) {
  final repo = ref.watch(transactionsRepositoryProvider);
  return AddTransaction(repo);
});

final updateTransactionProvider = Provider<UpdateTransaction>((ref) {
  final repo = ref.watch(transactionsRepositoryProvider);
  return UpdateTransaction(repo);
});

final deleteTransactionProvider = Provider<DeleteTransaction>((ref) {
  final repo = ref.watch(transactionsRepositoryProvider);
  return DeleteTransaction(repo);
});

final watchTransactionsProvider = Provider<WatchTransactions>((ref) {
  final repo = ref.watch(transactionsRepositoryProvider);
  return WatchTransactions(repo);
});

final searchTransactionsProvider = Provider<SearchTransactions>((ref) {
  return SearchTransactions();
});

final filterTransactionsProvider = Provider<FilterTransactions>((ref) {
  return FilterTransactions();
});

final transactionsStreamProvider = StreamProvider<List<Transaction>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    loading: () => const Stream.empty(),
    authenticated: (user) =>
        ref.watch(transactionsRepositoryProvider).watchAll(user.uid),
    unauthenticated: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});
