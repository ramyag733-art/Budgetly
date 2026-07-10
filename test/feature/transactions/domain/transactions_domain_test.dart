import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/domain/failures/transaction_failure.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:budgetly/features/transactions/domain/usecases/add_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/filter_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/search_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/update_transaction.dart';

class MockTransactionsRepository extends Mock
    implements TransactionsRepository {}

void main() {
  late MockTransactionsRepository mockRepository;
  late AddTransaction addTransaction;
  late UpdateTransaction updateTransaction;
  late DeleteTransaction deleteTransaction;
  late SearchTransactions searchTransactions;
  late FilterTransactions filterTransactions;

  final testDate = DateTime(2026, 7, 6);
  final validTransaction = Transaction(
    id: 'tx-123',
    amount: 100.0,
    type: 'expense',
    categoryId: 'cat-abc',
    accountId: 'acc-main',
    notes: 'Shopping test note',
    transactionDate: testDate,
    createdAt: testDate,
    updatedAt: testDate,
  );

  setUp(() {
    mockRepository = MockTransactionsRepository();
    addTransaction = AddTransaction(mockRepository);
    updateTransaction = UpdateTransaction(mockRepository);
    deleteTransaction = DeleteTransaction(mockRepository);
    searchTransactions = SearchTransactions();
    filterTransactions = FilterTransactions();
    registerFallbackValue(validTransaction);
  });

  group('AddTransaction Use Case', () {
    test(
      'should return validation failure when amount is zero or negative',
      () async {
        final invalidTx = validTransaction.copyWith(amount: 0.0);
        final result = await addTransaction(invalidTx);
        expect(
          result,
          const Left<TransactionFailure, void>(
            TransactionValidationFailure('Amount must be greater than zero.'),
          ),
        );

        final negativeTx = validTransaction.copyWith(amount: -5.0);
        final resultNeg = await addTransaction(negativeTx);
        expect(
          resultNeg,
          const Left<TransactionFailure, void>(
            TransactionValidationFailure('Amount must be greater than zero.'),
          ),
        );
      },
    );

    test(
      'should return validation failure when categoryId is empty or null',
      () async {
        final invalidTx = validTransaction.copyWith(categoryId: '');
        final result = await addTransaction(invalidTx);
        expect(
          result,
          const Left<TransactionFailure, void>(
            TransactionValidationFailure('A category must be selected.'),
          ),
        );

        final nullCategoryTx = Transaction(
          id: 'tx-123',
          amount: 10.0,
          type: 'expense',
          accountId: 'acc-main',
          transactionDate: testDate,
          createdAt: testDate,
          updatedAt: testDate,
        );
        final resultNull = await addTransaction(nullCategoryTx);
        expect(
          resultNull,
          const Left<TransactionFailure, void>(
            TransactionValidationFailure('A category must be selected.'),
          ),
        );
      },
    );

    test('should call repository.addTransaction on valid data', () async {
      when(
        () => mockRepository.addTransaction(any()),
      ).thenAnswer((_) async => const Right<TransactionFailure, void>(null));

      final result = await addTransaction(validTransaction);
      expect(result, const Right<TransactionFailure, void>(null));
      verify(() => mockRepository.addTransaction(validTransaction)).called(1);
    });
  });

  group('UpdateTransaction Use Case', () {
    test(
      'should return validation failure on invalid amount or category',
      () async {
        final invalidTx = validTransaction.copyWith(amount: -1.0);
        final result = await updateTransaction(invalidTx);
        expect(
          result,
          const Left<TransactionFailure, void>(
            TransactionValidationFailure('Amount must be greater than zero.'),
          ),
        );
      },
    );

    test('should call repository.updateTransaction on valid data', () async {
      when(
        () => mockRepository.updateTransaction(any()),
      ).thenAnswer((_) async => const Right<TransactionFailure, void>(null));

      final result = await updateTransaction(validTransaction);
      expect(result, const Right<TransactionFailure, void>(null));
      verify(
        () => mockRepository.updateTransaction(validTransaction),
      ).called(1);
    });
  });

  group('DeleteTransaction Use Case', () {
    test('should return failure on empty id', () async {
      final result = await deleteTransaction('');
      expect(
        result,
        const Left<TransactionFailure, void>(
          TransactionValidationFailure('Transaction ID cannot be empty.'),
        ),
      );
    });

    test('should call repository.deleteTransaction on valid id', () async {
      when(
        () => mockRepository.deleteTransaction(any()),
      ).thenAnswer((_) async => const Right<TransactionFailure, void>(null));

      final result = await deleteTransaction('tx-123');
      expect(result, const Right<TransactionFailure, void>(null));
      verify(() => mockRepository.deleteTransaction('tx-123')).called(1);
    });
  });

  group('SearchTransactions Use Case', () {
    final list = [
      validTransaction,
      validTransaction.copyWith(id: 'tx-2', notes: 'Dinner with friends'),
      validTransaction.copyWith(id: 'tx-3', notes: null),
    ];

    test('should return entire list on empty query', () {
      final result = searchTransactions(list, '');
      expect(result.length, 3);
    });

    test('should match queries case-insensitively', () {
      final result = searchTransactions(list, 'DINNER');
      expect(result.length, 1);
      expect(result.first.id, 'tx-2');
    });

    test('should return empty list when no matches found', () {
      final result = searchTransactions(list, 'rent payment');
      expect(result.isEmpty, true);
    });
  });

  group('FilterTransactions Use Case', () {
    final list = [
      validTransaction.copyWith(
        id: 'tx-1',
        type: 'expense',
        categoryId: 'cat-1',
        transactionDate: DateTime(2026, 7, 1),
      ),
      validTransaction.copyWith(
        id: 'tx-2',
        type: 'income',
        categoryId: 'cat-2',
        transactionDate: DateTime(2026, 7, 5),
      ),
      validTransaction.copyWith(
        id: 'tx-3',
        type: 'expense',
        categoryId: 'cat-2',
        transactionDate: DateTime(2026, 7, 10),
      ),
    ];

    test('should filter by type', () {
      final result = filterTransactions(list, type: 'income');
      expect(result.length, 1);
      expect(result.first.id, 'tx-2');
    });

    test('should filter by categoryId', () {
      final result = filterTransactions(list, categoryId: 'cat-2');
      expect(result.length, 2);
      expect(result.any((t) => t.id == 'tx-2'), true);
      expect(result.any((t) => t.id == 'tx-3'), true);
    });

    test('should filter by date ranges', () {
      final result = filterTransactions(
        list,
        startDate: DateTime(2026, 7, 4),
        endDate: DateTime(2026, 7, 8),
      );
      expect(result.length, 1);
      expect(result.first.id, 'tx-2');
    });
  });
}
