import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/transactions/domain/entities/transaction.dart'
    as domain;
import 'package:budgetly/features/transactions/domain/failures/transaction_failure.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';

class TransactionsRepositoryImpl implements TransactionsRepository {
  final db.AppDatabase _database;

  TransactionsRepositoryImpl(this._database);

  @override
  Stream<List<domain.Transaction>> watchRecent(
    String userId, {
    int limit = 10,
  }) {
    return (_database.select(_database.transactions)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.isDeleted.equals(false))
          ..orderBy([
            (tbl) =>
                OrderingTerm(expression: tbl.date, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .watch()
        .map((rows) => rows.map(_mapToDomain).toList());
  }

  @override
  Stream<double> watchBalance(String userId) {
    return (_database.select(_database.transactions)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.isDeleted.equals(false)))
        .watch()
        .map((rows) {
          double balance = 0.0;
          for (final row in rows) {
            if (row.type == 'income') {
              balance += row.amount;
            } else if (row.type == 'expense') {
              balance -= row.amount;
            }
          }
          return balance;
        });
  }

  @override
  Stream<double> watchMonthlyExpenses(String userId, int month, int year) {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(
      year,
      month + 1,
      1,
    ).subtract(const Duration(microseconds: 1));

    return (_database.select(_database.transactions)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.type.equals('expense'))
          ..where((tbl) => tbl.isDeleted.equals(false))
          ..where((tbl) => tbl.date.isBetweenValues(startOfMonth, endOfMonth)))
        .watch()
        .map((rows) => rows.fold(0.0, (sum, row) => sum + row.amount));
  }

  @override
  Stream<double> watchMonthlyIncome(String userId, int month, int year) {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(
      year,
      month + 1,
      1,
    ).subtract(const Duration(microseconds: 1));

    return (_database.select(_database.transactions)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.type.equals('income'))
          ..where((tbl) => tbl.isDeleted.equals(false))
          ..where((tbl) => tbl.date.isBetweenValues(startOfMonth, endOfMonth)))
        .watch()
        .map((rows) => rows.fold(0.0, (sum, row) => sum + row.amount));
  }

  @override
  Stream<List<domain.Transaction>> watchAll(String userId) {
    return (_database.select(_database.transactions)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.isDeleted.equals(false))
          ..orderBy([
            (tbl) =>
                OrderingTerm(expression: tbl.date, mode: OrderingMode.desc),
          ]))
        .watch()
        .map((rows) => rows.map(_mapToDomain).toList());
  }

  @override
  Future<Either<TransactionFailure, void>> addTransaction(
    domain.Transaction transaction,
  ) async {
    try {
      await _database
          .into(_database.transactions)
          .insertOnConflictUpdate(
            db.TransactionsCompanion(
              id: Value(transaction.id),
              userId: Value(transaction.accountId),
              type: Value(transaction.type),
              amount: Value(transaction.amount),
              categoryId: Value(transaction.categoryId),
              note: Value(transaction.notes),
              date: Value(transaction.transactionDate),
              attachmentUrl: Value(transaction.receiptImagePath),
              isDeleted: Value(transaction.isDeleted),
              deletedAt: Value(transaction.deletedAt),
              createdAt: Value(transaction.createdAt),
              updatedAt: Value(transaction.updatedAt),
              pendingSync: Value(transaction.pendingSync),
            ),
          );
      return const Right(null);
    } catch (e) {
      return Left(TransactionDatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<TransactionFailure, void>> updateTransaction(
    domain.Transaction transaction,
  ) async {
    try {
      await _database
          .into(_database.transactions)
          .insertOnConflictUpdate(
            db.TransactionsCompanion(
              id: Value(transaction.id),
              userId: Value(transaction.accountId),
              type: Value(transaction.type),
              amount: Value(transaction.amount),
              categoryId: Value(transaction.categoryId),
              note: Value(transaction.notes),
              date: Value(transaction.transactionDate),
              attachmentUrl: Value(transaction.receiptImagePath),
              isDeleted: Value(transaction.isDeleted),
              deletedAt: Value(transaction.deletedAt),
              createdAt: Value(transaction.createdAt),
              updatedAt: Value(transaction.updatedAt),
              pendingSync: Value(transaction.pendingSync),
            ),
          );
      return const Right(null);
    } catch (e) {
      return Left(TransactionDatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<TransactionFailure, void>> deleteTransaction(
    String transactionId,
  ) async {
    try {
      final now = DateTime.now();
      await (_database.update(
        _database.transactions,
      )..where((tbl) => tbl.id.equals(transactionId))).write(
        db.TransactionsCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(now),
          updatedAt: Value(now),
          pendingSync: const Value(true),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(TransactionDatabaseFailure(e.toString()));
    }
  }

  domain.Transaction _mapToDomain(db.Transaction tx) {
    return domain.Transaction(
      id: tx.id,
      amount: tx.amount,
      type: tx.type,
      categoryId: tx.categoryId,
      accountId: tx.userId,
      notes: tx.note,
      receiptImagePath: tx.attachmentUrl,
      transactionDate: tx.date,
      createdAt: tx.createdAt,
      updatedAt: tx.updatedAt,
      isDeleted: tx.isDeleted,
      deletedAt: tx.deletedAt,
      pendingSync: tx.pendingSync,
    );
  }
}
