import 'package:dartz/dartz.dart';
import 'package:budgetly/features/transactions/domain/failures/transaction_failure.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';

class DeleteTransaction {
  final TransactionsRepository _repository;

  DeleteTransaction(this._repository);

  Future<Either<TransactionFailure, void>> call(String id) async {
    if (id.trim().isEmpty) {
      return const Left(
        TransactionValidationFailure('Transaction ID cannot be empty.'),
      );
    }
    return _repository.deleteTransaction(id);
  }
}
