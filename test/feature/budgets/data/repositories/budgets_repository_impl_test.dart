import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/budgets/data/repositories/budgets_repository_impl.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart'
    as domain;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late db.AppDatabase database;
  late BudgetsRepositoryImpl repository;

  final testDate = DateTime(2026, 7, 6);
  final userId = 'user-123';
  final categoryId = 'cat-123';

  setUp(() async {
    database = db.AppDatabase.memory();
    repository = BudgetsRepositoryImpl(database);

    // Insert dummy category to satisfy foreign key constraint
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

  final testBudget = domain.Budget(
    id: 'bgt-1',
    userId: userId,
    categoryId: categoryId,
    amount: 350.0,
    periodMonth: 7,
    periodYear: 2026,
    updatedAt: testDate,
    isDeleted: false,
    pendingSync: true,
  );

  final overallBudget = domain.Budget(
    id: 'bgt-overall',
    userId: userId,
    categoryId: null, // Null category represents overall budget
    amount: 2000.0,
    periodMonth: 7,
    periodYear: 2026,
    updatedAt: testDate,
    isDeleted: false,
    pendingSync: true,
  );

  group('BudgetsRepositoryImpl Tests', () {
    test('setBudget inserts correctly and watchAll streams it', () async {
      final setResult = await repository.setBudget(testBudget);
      expect(setResult.isRight(), true);

      final budgets = await repository.watchAll(userId, 7, 2026).first;
      expect(budgets.length, 1);
      expect(budgets.first.id, testBudget.id);
      expect(budgets.first.amount, testBudget.amount);
      expect(budgets.first.categoryId, testBudget.categoryId);
    });

    test('watchByCategory streams specific category budget', () async {
      await repository.setBudget(testBudget);
      await repository.setBudget(overallBudget);

      // Stream category specific
      final catBudget = await repository
          .watchByCategory(userId, categoryId, 7, 2026)
          .first;
      expect(catBudget, isNotNull);
      expect(catBudget!.id, testBudget.id);
      expect(catBudget.amount, 350.0);

      // Stream overall (null categoryId)
      final overBudget = await repository
          .watchByCategory(userId, null, 7, 2026)
          .first;
      expect(overBudget, isNotNull);
      expect(overBudget!.id, overallBudget.id);
      expect(overBudget.amount, 2000.0);
    });

    test('setBudget overwrites existing record on id conflict', () async {
      await repository.setBudget(testBudget);

      final updatedBudget = testBudget.copyWith(amount: 500.0);
      final updateResult = await repository.setBudget(updatedBudget);
      expect(updateResult.isRight(), true);

      final budgets = await repository.watchAll(userId, 7, 2026).first;
      expect(budgets.length, 1);
      expect(budgets.first.amount, 500.0);
    });

    test('deleteBudget soft deletes the record by setting flags', () async {
      await repository.setBudget(testBudget);

      final deleteResult = await repository.deleteBudget(testBudget.id);
      expect(deleteResult.isRight(), true);

      // watchAll filters out soft-deleted budgets
      final activeBudgets = await repository.watchAll(userId, 7, 2026).first;
      expect(activeBudgets.isEmpty, true);

      // watchByCategory filters out soft-deleted budgets
      final catBudget = await repository
          .watchByCategory(userId, categoryId, 7, 2026)
          .first;
      expect(catBudget, isNull);

      // Check database directly to ensure it was only soft-deleted (isDeleted = true)
      final rawBudgets = await database.select(database.budgets).get();
      expect(rawBudgets.length, 1);
      expect(rawBudgets.first.isDeleted, true);
      expect(rawBudgets.first.pendingSync, true);
    });

    test('deleteBudget returns Left on non-existent budget id', () async {
      final deleteResult = await repository.deleteBudget('invalid-id');
      expect(deleteResult.isLeft(), true);
    });
  });
}
