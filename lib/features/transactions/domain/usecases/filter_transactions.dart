import 'package:budgetly/features/transactions/domain/entities/transaction.dart';

class FilterTransactions {
  List<Transaction> call(
    List<Transaction> transactions, {
    String? categoryId,
    String? type,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return transactions.where((tx) {
      if (categoryId != null &&
          categoryId.isNotEmpty &&
          tx.categoryId != categoryId) {
        return false;
      }
      if (type != null && type.isNotEmpty && tx.type != type) {
        return false;
      }
      if (startDate != null && tx.transactionDate.isBefore(startDate)) {
        return false;
      }
      if (endDate != null && tx.transactionDate.isAfter(endDate)) {
        return false;
      }
      return true;
    }).toList();
  }
}
