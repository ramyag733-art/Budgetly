import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart';
import 'package:budgetly/features/budgets/domain/failures/budget_failure.dart';
import 'package:budgetly/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:budgetly/features/budgets/domain/usecases/add_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/delete_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/update_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budgets.dart';

class MockBudgetsRepository extends Mock implements BudgetsRepository {}

void main() {
  late MockBudgetsRepository repository;
  late AddBudget addBudget;
  late UpdateBudget updateBudget;
  late DeleteBudget deleteBudget;
  late WatchBudgets watchBudgets;

  final testDate = DateTime(2026, 7, 1);
  final validBudget = Budget(
    id: 'bgt-1',
    userId: 'user-1',
    categoryId: 'cat-food',
    amount: 500,
    periodMonth: 7,
    periodYear: 2026,
    updatedAt: testDate,
  );

  setUp(() {
    registerFallbackValue(validBudget);
    repository = MockBudgetsRepository();
    addBudget = AddBudget(repository);
    updateBudget = UpdateBudget(repository);
    deleteBudget = DeleteBudget(repository);
    watchBudgets = WatchBudgets(repository);

    // Default stubs
    when(
      () => repository.setBudget(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.deleteBudget(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.watchAll(any(), any(), any()),
    ).thenAnswer((_) => Stream.value([validBudget]));
  });

  // ─────────────────────────────────────────────────────────────────────────
  // AddBudget
  // ─────────────────────────────────────────────────────────────────────────
  group('AddBudget Use Case', () {
    test('returns validation failure when amount is zero', () async {
      final result = await addBudget(validBudget.copyWith(amount: 0));
      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<BudgetValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns validation failure when amount is negative', () async {
      final result = await addBudget(validBudget.copyWith(amount: -10));
      expect(result.isLeft(), true);
    });

    test('returns validation failure when userId is empty', () async {
      final result = await addBudget(validBudget.copyWith(userId: ''));
      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f.message, contains('authenticated')),
        (_) => fail('Expected Left'),
      );
    });

    test('returns validation failure when periodMonth out of range', () async {
      final result = await addBudget(validBudget.copyWith(periodMonth: 13));
      expect(result.isLeft(), true);
    });

    test('returns validation failure when periodYear < 2000', () async {
      final result = await addBudget(validBudget.copyWith(periodYear: 1999));
      expect(result.isLeft(), true);
    });

    test('calls repository.setBudget on valid data', () async {
      final result = await addBudget(validBudget);
      expect(result.isRight(), true);
      verify(() => repository.setBudget(validBudget)).called(1);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // UpdateBudget
  // ─────────────────────────────────────────────────────────────────────────
  group('UpdateBudget Use Case', () {
    test('returns validation failure when id is empty', () async {
      final result = await updateBudget(validBudget.copyWith(id: ''));
      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f.message, contains('id')),
        (_) => fail('Expected Left'),
      );
    });

    test('returns validation failure when amount is zero', () async {
      final result = await updateBudget(validBudget.copyWith(amount: 0));
      expect(result.isLeft(), true);
    });

    test('calls repository.setBudget on valid data', () async {
      final result = await updateBudget(validBudget);
      expect(result.isRight(), true);
      verify(() => repository.setBudget(validBudget)).called(1);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // DeleteBudget
  // ─────────────────────────────────────────────────────────────────────────
  group('DeleteBudget Use Case', () {
    test('returns validation failure on empty id', () async {
      final result = await deleteBudget('');
      expect(result.isLeft(), true);
    });

    test('calls repository.deleteBudget on valid id', () async {
      final result = await deleteBudget('bgt-1');
      expect(result.isRight(), true);
      verify(() => repository.deleteBudget('bgt-1')).called(1);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // WatchBudgets
  // ─────────────────────────────────────────────────────────────────────────
  group('WatchBudgets Use Case', () {
    test('delegates to repository.watchAll', () async {
      final stream = watchBudgets('user-1', 7, 2026);
      final budgets = await stream.first;
      expect(budgets, [validBudget]);
      verify(() => repository.watchAll('user-1', 7, 2026)).called(1);
    });
  });
}
