import 'package:dartz/dartz.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/domain/failures/transaction_failure.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';

class UpdateTransaction {
  final TransactionsRepository _repository;

  UpdateTransaction(this._repository);

  Future<Either<TransactionFailure, void>> call(Transaction transaction) async {
    if (transaction.amount <= 0) {
      return const Left(
        TransactionValidationFailure('Amount must be greater than zero.'),
      );
    }
    if (transaction.categoryId == null ||
        transaction.categoryId!.trim().isEmpty) {
      return const Left(
        TransactionValidationFailure('A category must be selected.'),
      );
    }
    return _repository.updateTransaction(transaction);
  }
}
