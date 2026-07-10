import 'package:budgetly/features/transactions/domain/entities/transaction.dart';

class SearchTransactions {
  List<Transaction> call(List<Transaction> transactions, String query) {
    if (query.trim().isEmpty) {
      return transactions;
    }
    final lowercaseQuery = query.toLowerCase().trim();
    return transactions.where((tx) {
      return tx.notes?.toLowerCase().contains(lowercaseQuery) ?? false;
    }).toList();
  }
}
