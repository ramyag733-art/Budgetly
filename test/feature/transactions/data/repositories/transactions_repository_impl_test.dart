import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart'
    as domain;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late db.AppDatabase database;
  late TransactionsRepositoryImpl repository;

  final testDate = DateTime(2026, 7, 6);
  final userId = 'user-123';
  final categoryId = 'cat-123';

  setUp(() async {
    database = db.AppDatabase.memory();
    repository = TransactionsRepositoryImpl(database);

    // Insert dummy category to avoid foreign key errors
    await database
        .into(database.categories)
        .insert(
          db.CategoriesCompanion.insert(
            id: categoryId,
            userId: userId,
            name: 'Food',
            type: 'expense',
            icon: 'restaurant',
            color: '0xFFE03131',
            updatedAt: testDate,
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  final testTx = domain.Transaction(
    id: 'tx-1',
    amount: 120.0,
    type: 'expense',
    categoryId: categoryId,
    accountId: userId,
    notes: 'Coffee & donuts',
    receiptImagePath: '/path/to/img.png',
    transactionDate: testDate,
    createdAt: testDate,
    updatedAt: testDate,
    isDeleted: false,
    pendingSync: true,
  );

  group('TransactionsRepositoryImpl Tests', () {
    test('addTransaction inserts correctly and watchAll streams it', () async {
      final addResult = await repository.addTransaction(testTx);
      expect(addResult.isRight(), true);

      final streamResult = await repository.watchAll(userId).first;
      expect(streamResult.length, 1);
      expect(streamResult.first.id, testTx.id);
      expect(streamResult.first.notes, testTx.notes);
      expect(streamResult.first.amount, testTx.amount);
    });

    test('updateTransaction modifies record details', () async {
      await repository.addTransaction(testTx);

      final updatedTx = testTx.copyWith(
        amount: 150.0,
        notes: 'Coffee & extra donuts',
      );

      final updateResult = await repository.updateTransaction(updatedTx);
      expect(updateResult.isRight(), true);

      final streamResult = await repository.watchAll(userId).first;
      expect(streamResult.length, 1);
      expect(streamResult.first.amount, 150.0);
      expect(streamResult.first.notes, 'Coffee & extra donuts');
    });

    test('deleteTransaction performs soft delete setting flags', () async {
      await repository.addTransaction(testTx);

      final deleteResult = await repository.deleteTransaction(testTx.id);
      expect(deleteResult.isRight(), true);

      // watchAll filters out soft-deleted items automatically
      final activeList = await repository.watchAll(userId).first;
      expect(activeList.isEmpty, true);

      // Verify that the record is still in the database with soft-delete flags
      final rawRecords = await database.select(database.transactions).get();
      expect(rawRecords.length, 1);
      expect(rawRecords.first.isDeleted, true);
      expect(rawRecords.first.deletedAt != null, true);
      expect(rawRecords.first.pendingSync, true);
    });

    test(
      'watchRecent streams records limited and ordered by date descending',
      () async {
        await repository.addTransaction(testTx);
        await repository.addTransaction(
          testTx.copyWith(
            id: 'tx-2',
            transactionDate: testDate.add(const Duration(days: 1)),
          ),
        );
        await repository.addTransaction(
          testTx.copyWith(
            id: 'tx-3',
            transactionDate: testDate.subtract(const Duration(days: 1)),
          ),
        );

        final recent = await repository.watchRecent(userId, limit: 2).first;
        expect(recent.length, 2);
        expect(recent[0].id, 'tx-2'); // Most recent date
        expect(recent[1].id, 'tx-1');
      },
    );

    test('watchBalance calculates total reactive net balance', () async {
      await repository.addTransaction(testTx); // expense 120.0
      await repository.addTransaction(
        testTx.copyWith(id: 'tx-2', amount: 200.0, type: 'income'),
      ); // income 200.0

      final balance = await repository.watchBalance(userId).first;
      expect(balance, 80.0); // 200.0 - 120.0
    });

    test(
      'watchMonthlyExpenses / watchMonthlyIncome calculates aggregates',
      () async {
        await repository.addTransaction(testTx); // expense 120.0
        await repository.addTransaction(
          testTx.copyWith(
            id: 'tx-2',
            amount: 50.0,
            type: 'expense',
            transactionDate: testDate.add(const Duration(days: 2)),
          ),
        ); // expense 50.0 in same month
        await repository.addTransaction(
          testTx.copyWith(
            id: 'tx-3',
            amount: 30.0,
            type: 'expense',
            transactionDate: DateTime(2026, 8, 1),
          ),
        ); // expense 30.0 in different month

        final expenses = await repository
            .watchMonthlyExpenses(userId, 7, 2026)
            .first;
        expect(expenses, 170.0); // 120.0 + 50.0
      },
    );
  });
}
