import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';

class WatchTransactions {
  final TransactionsRepository _repository;

  WatchTransactions(this._repository);

  Stream<List<Transaction>> call(String userId) {
    return _repository.watchAll(userId);
  }
}
