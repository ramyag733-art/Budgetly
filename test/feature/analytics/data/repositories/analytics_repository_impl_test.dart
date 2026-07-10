import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late db.AppDatabase database;
  late AnalyticsRepositoryImpl repository;

  final testDate = DateTime(2026, 7, 7);
  final userId = 'user-123';

  setUp(() async {
    database = db.AppDatabase.memory();
    repository = AnalyticsRepositoryImpl(database);

    // Seed dummy categories
    await database
        .into(database.categories)
        .insert(
          db.CategoriesCompanion.insert(
            id: 'cat-food',
            userId: userId,
            name: 'Dining Out',
            type: 'expense',
            icon: 'restaurant',
            color: '0xFFF03E3E',
            updatedAt: testDate,
          ),
        );

    await database
        .into(database.categories)
        .insert(
          db.CategoriesCompanion.insert(
            id: 'cat-salary',
            userId: userId,
            name: 'Salary Check',
            type: 'income',
            icon: 'work',
            color: '0xFF0CA678',
            updatedAt: testDate,
          ),
        );

    // Seed dummy transactions
    await database
        .into(database.transactions)
        .insert(
          db.TransactionsCompanion.insert(
            id: 'tx-1',
            userId: userId,
            type: 'expense',
            amount: 50.0,
            categoryId: const Value('cat-food'),
            date: testDate,
            createdAt: testDate,
            updatedAt: testDate,
          ),
        );

    await database
        .into(database.transactions)
        .insert(
          db.TransactionsCompanion.insert(
            id: 'tx-2',
            userId: userId,
            type: 'income',
            amount: 500.0,
            categoryId: const Value('cat-salary'),
            date: testDate,
            createdAt: testDate,
            updatedAt: testDate,
          ),
        );

    await database
        .into(database.transactions)
        .insert(
          db.TransactionsCompanion.insert(
            id: 'tx-3',
            userId: userId,
            type: 'expense',
            amount: 150.0,
            categoryId: const Value('cat-food'),
            date: testDate.add(const Duration(days: 1)),
            createdAt: testDate,
            updatedAt: testDate,
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  group('AnalyticsRepositoryImpl Integration Tests', () {
    test(
      'watchSummary aggregates income, expenses, and highest category keys',
      () async {
        final summary = await repository
            .watchSummary(
              userId,
              testDate.subtract(const Duration(days: 1)),
              testDate.add(const Duration(days: 2)),
            )
            .first;

        expect(summary.totalIncome, 5000.0 / 10); // 500.0
        expect(summary.totalExpense, 200.0); // 50 + 150
        expect(summary.savings, 300.0);
        expect(summary.highestSpendingCategory, 'Dining Out');
        expect(summary.highestIncomeCategory, 'Salary Check');
      },
    );

    test(
      'watchExpenseByCategory resolves properties and computes percentages',
      () async {
        final list = await repository
            .watchExpenseByCategory(
              userId,
              testDate.subtract(const Duration(days: 1)),
              testDate.add(const Duration(days: 2)),
            )
            .first;

        expect(list.length, 1);
        expect(list.first.categoryId, 'cat-food');
        expect(list.first.categoryName, 'Dining Out');
        expect(list.first.amount, 200.0);
        expect(list.first.percentage, 1.0); // 100% of expense
      },
    );

    test(
      'watchIncomeExpenseTrend groups points correctly by normalized dates',
      () async {
        final trend = await repository
            .watchIncomeExpenseTrend(
              userId,
              testDate.subtract(const Duration(days: 1)),
              testDate.add(const Duration(days: 2)),
            )
            .first;

        expect(trend.length, 2); // 2 distinct days: July 7, July 8
        expect(trend[0].income, 500.0);
        expect(trend[0].expense, 50.0);
        expect(trend[1].income, 0.0);
        expect(trend[1].expense, 150.0);
      },
    );

    test(
      'watchMonthlyAnalytics groups timeline aggregates chronologically by month',
      () async {
        final list = await repository
            .watchMonthlyAnalytics(
              userId,
              testDate.subtract(const Duration(days: 1)),
              testDate.add(const Duration(days: 2)),
            )
            .first;

        expect(list.length, 1);
        expect(list.first.monthName, 'Jul');
        expect(list.first.income, 500.0);
        expect(list.first.expense, 200.0);
      },
    );
  });
}
