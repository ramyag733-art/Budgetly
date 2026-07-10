import '../repositories/transactions_repository.dart';

class WatchBalance {
  final TransactionsRepository repository;

  WatchBalance(this.repository);

  Stream<double> call(String userId) {
    return repository.watchBalance(userId);
  }
}
