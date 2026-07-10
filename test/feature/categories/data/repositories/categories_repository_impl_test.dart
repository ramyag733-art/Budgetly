import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart'
    as domain;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late db.AppDatabase database;
  late CategoriesRepositoryImpl repository;

  final testDate = DateTime(2026, 7, 6);
  final userId = 'user-123';

  final testCategory = domain.Category(
    id: 'cat-lunch',
    userId: userId,
    name: 'Lunch Out',
    type: 'expense',
    icon: 'restaurant',
    color: '0xFFE03131',
    updatedAt: testDate,
  );

  setUp(() {
    database = db.AppDatabase.memory();
    repository = CategoriesRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('CategoriesRepositoryImpl Tests', () {
    test('isEmpty returns true initially and false after insert', () async {
      expect(await repository.isEmpty(), true);

      await repository.add(testCategory);
      expect(await repository.isEmpty(), false);
    });

    test('add inserts record and watchAll streams active items', () async {
      final result = await repository.add(testCategory);
      expect(result.isRight(), true);

      final list = await repository.watchAll(userId).first;
      expect(list.length, 1);
      expect(list.first.id, testCategory.id);
      expect(list.first.name, testCategory.name);
    });

    test('watchVisible excludes hidden categories', () async {
      await repository.add(testCategory);

      // Initially visible
      final visible = await repository.watchVisible(userId).first;
      expect(visible.length, 1);

      // Hide it
      await repository.hideCategory(testCategory.id);

      final afterHide = await repository.watchVisible(userId).first;
      expect(afterHide.isEmpty, true);

      // All still includes it in watchAll
      final all = await repository.watchAll(userId).first;
      expect(all.length, 1);
      expect(all.first.isHidden, true);
    });

    test('unhideCategory restores a hidden category to watchVisible', () async {
      await repository.add(testCategory);
      await repository.hideCategory(testCategory.id);

      var visible = await repository.watchVisible(userId).first;
      expect(visible.isEmpty, true);

      await repository.unhideCategory(testCategory.id);

      visible = await repository.watchVisible(userId).first;
      expect(visible.length, 1);
      expect(visible.first.isHidden, false);
    });

    test('hideCategory sets pendingSync flag', () async {
      await repository.add(testCategory);
      final result = await repository.hideCategory(testCategory.id);
      expect(result.isRight(), true);

      final raw = await database.select(database.categories).get();
      expect(raw.first.isHidden, true);
      expect(raw.first.pendingSync, true);
    });

    test('updateCategory modifies columns properly', () async {
      await repository.add(testCategory);

      final updated = testCategory.copyWith(
        name: 'Fine Dining',
        color: '0xFF37B24D',
      );

      final result = await repository.updateCategory(updated);
      expect(result.isRight(), true);

      final list = await repository.watchAll(userId).first;
      expect(list.length, 1);
      expect(list.first.name, 'Fine Dining');
      expect(list.first.color, '0xFF37B24D');
    });

    test('deleteCategory marks category soft deleted with timestamp', () async {
      await repository.add(testCategory);

      final result = await repository.deleteCategory(testCategory.id);
      expect(result.isRight(), true);

      // watchAll excludes soft-deleted items automatically
      final activeList = await repository.watchAll(userId).first;
      expect(activeList.isEmpty, true);

      // Verify row remains in sqlite with flags set
      final raw = await database.select(database.categories).get();
      expect(raw.length, 1);
      expect(raw.first.isDeleted, true);
      expect(raw.first.deletedAt != null, true);
      expect(raw.first.pendingSync, true);
    });

    test('seedDefaultCategories populates default categories list', () async {
      final result = await repository.seedDefaultCategories(userId);
      expect(result.isRight(), true);

      final list = await repository.watchAll(userId).first;
      expect(list.length, 12); // system defaults total
      expect(list.any((c) => c.name == 'Salary'), true);
      expect(list.any((c) => c.name == 'Food'), true);
    });

    test(
      'seedDefaultCategories seeds both income and expense defaults',
      () async {
        await repository.seedDefaultCategories(userId);

        final all = await repository.watchAll(userId).first;
        final income = all.where((c) => c.type == 'income').toList();
        final expense = all.where((c) => c.type == 'expense').toList();

        expect(income.isNotEmpty, true);
        expect(expense.isNotEmpty, true);
        expect(income.every((c) => c.isDefault), true);
        expect(expense.every((c) => c.isDefault), true);
      },
    );

    test('seeded defaults are all visible by default', () async {
      await repository.seedDefaultCategories(userId);

      final visible = await repository.watchVisible(userId).first;
      final all = await repository.watchAll(userId).first;

      // None should be hidden initially
      expect(visible.length, all.length);
    });
  });
}
