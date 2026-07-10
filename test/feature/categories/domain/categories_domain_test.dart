import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/domain/failures/category_failure.dart';
import 'package:budgetly/features/categories/domain/repositories/categories_repository.dart';
import 'package:budgetly/features/categories/domain/usecases/add_category.dart';
import 'package:budgetly/features/categories/domain/usecases/update_category.dart';
import 'package:budgetly/features/categories/domain/usecases/delete_category.dart';
import 'package:budgetly/features/categories/domain/usecases/watch_categories.dart';
import 'package:budgetly/features/categories/domain/usecases/search_categories.dart';

class MockCategoriesRepository extends Mock implements CategoriesRepository {}

void main() {
  late MockCategoriesRepository repository;
  late AddCategory addCategory;
  late UpdateCategory updateCategory;
  late DeleteCategory deleteCategory;
  late WatchCategories watchCategories;
  late SearchCategories searchCategories;

  final testDate = DateTime(2026, 7, 6);
  final validCategory = Category(
    id: 'cat-1',
    userId: 'user-1',
    name: 'Dining Out',
    type: 'expense',
    icon: 'restaurant',
    color: '0xFFE03131',
    updatedAt: testDate,
  );

  setUp(() {
    repository = MockCategoriesRepository();
    addCategory = AddCategory(repository);
    updateCategory = UpdateCategory(repository);
    deleteCategory = DeleteCategory(repository);
    watchCategories = WatchCategories(repository);
    searchCategories = const SearchCategories();

    registerFallbackValue(validCategory);
  });

  group('AddCategory & UpdateCategory Validations', () {
    test('validation failure on empty name', () async {
      final invalid = validCategory.copyWith(name: '  ');

      final addResult = await addCategory(invalid);
      expect(
        addResult,
        const Left<CategoryFailure, void>(
          CategoryValidationFailure('Category name cannot be empty.'),
        ),
      );

      final updateResult = await updateCategory(invalid);
      expect(
        updateResult,
        const Left<CategoryFailure, void>(
          CategoryValidationFailure('Category name cannot be empty.'),
        ),
      );
    });

    test('validation failure on invalid type', () async {
      final invalid = validCategory.copyWith(type: 'savings');

      final addResult = await addCategory(invalid);
      expect(
        addResult,
        const Left<CategoryFailure, void>(
          CategoryValidationFailure('Category type must be income or expense.'),
        ),
      );
    });

    test('validation failure on empty icon or color', () async {
      final invalidIcon = validCategory.copyWith(icon: '');
      final invalidColor = validCategory.copyWith(color: '');

      final addResult1 = await addCategory(invalidIcon);
      expect(
        addResult1,
        const Left<CategoryFailure, void>(
          CategoryValidationFailure('Category icon cannot be empty.'),
        ),
      );

      final addResult2 = await addCategory(invalidColor);
      expect(
        addResult2,
        const Left<CategoryFailure, void>(
          CategoryValidationFailure('Category color cannot be empty.'),
        ),
      );
    });

    test('calls repository when validation passes', () async {
      when(
        () => repository.add(any()),
      ).thenAnswer((_) async => const Right<CategoryFailure, void>(null));
      when(
        () => repository.updateCategory(any()),
      ).thenAnswer((_) async => const Right<CategoryFailure, void>(null));

      final addResult = await addCategory(validCategory);
      expect(addResult, const Right<CategoryFailure, void>(null));
      verify(() => repository.add(validCategory)).called(1);

      final updateResult = await updateCategory(validCategory);
      expect(updateResult, const Right<CategoryFailure, void>(null));
      verify(() => repository.updateCategory(validCategory)).called(1);
    });
  });

  group('DeleteCategory Use Case', () {
    test('returns failure on empty id', () async {
      final result = await deleteCategory(' ');
      expect(
        result,
        const Left<CategoryFailure, void>(
          CategoryValidationFailure('Category ID cannot be empty.'),
        ),
      );
    });

    test('calls repository on valid id', () async {
      when(
        () => repository.deleteCategory(any()),
      ).thenAnswer((_) async => const Right<CategoryFailure, void>(null));

      final result = await deleteCategory('cat-1');
      expect(result, const Right<CategoryFailure, void>(null));
      verify(() => repository.deleteCategory('cat-1')).called(1);
    });
  });

  group('WatchCategories Use Case', () {
    test('returns empty stream on empty userId', () async {
      final result = watchCategories(' ');
      expect(await result.first, isEmpty);
    });

    test('streams categories list from repository', () async {
      when(
        () => repository.watchAll(any()),
      ).thenAnswer((_) => Stream.value([validCategory]));

      final result = watchCategories('user-1');
      expect(await result.first, [validCategory]);
      verify(() => repository.watchAll('user-1')).called(1);
    });
  });

  group('SearchCategories Use Case', () {
    final list = [
      validCategory,
      validCategory.copyWith(id: 'cat-2', name: 'Salary', type: 'income'),
      validCategory.copyWith(id: 'cat-3', name: 'Groceries'),
    ];

    test('returns original list on empty query', () {
      final result = searchCategories(list, ' ');
      expect(result.length, 3);
    });

    test('filters list case-insensitively', () {
      final result = searchCategories(list, 'sal');
      expect(result.length, 1);
      expect(result.first.name, 'Salary');
    });
  });
}
