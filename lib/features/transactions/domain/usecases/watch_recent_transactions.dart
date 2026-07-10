import '../entities/transaction.dart';
import '../repositories/transactions_repository.dart';

class WatchRecentTransactions {
  final TransactionsRepository repository;

  WatchRecentTransactions(this.repository);

  Stream<List<Transaction>> call(String userId, {int limit = 10}) {
    return repository.watchRecent(userId, limit: limit);
  }
}
