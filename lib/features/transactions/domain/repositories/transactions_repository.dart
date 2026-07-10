import 'package:dartz/dartz.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/domain/failures/transaction_failure.dart';

abstract class TransactionsRepository {
  Stream<List<Transaction>> watchRecent(String userId, {int limit});
  Stream<double> watchBalance(String userId);
  Stream<double> watchMonthlyExpenses(String userId, int month, int year);
  Stream<double> watchMonthlyIncome(String userId, int month, int year);

  Stream<List<Transaction>> watchAll(String userId);
  Future<Either<TransactionFailure, void>> addTransaction(
    Transaction transaction,
  );
  Future<Either<TransactionFailure, void>> updateTransaction(
    Transaction transaction,
  );
  Future<Either<TransactionFailure, void>> deleteTransaction(
    String transactionId,
  );
}
