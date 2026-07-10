import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as auth;
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/domain/failures/transaction_failure.dart';
import 'package:budgetly/features/transactions/domain/usecases/add_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/filter_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/search_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/update_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/watch_transactions.dart';
import 'package:budgetly/features/transactions/presentation/providers/transaction_form_view_model.dart';
import 'package:budgetly/features/transactions/presentation/providers/transaction_list_view_model.dart';

class MockWatchTransactions extends Mock implements WatchTransactions {}

class MockSearchTransactions extends Mock implements SearchTransactions {}

class MockFilterTransactions extends Mock implements FilterTransactions {}

class MockDeleteTransaction extends Mock implements DeleteTransaction {}

class MockAddTransaction extends Mock implements AddTransaction {}

class MockUpdateTransaction extends Mock implements UpdateTransaction {}

class MockRef extends Mock implements Ref {}

class MockProviderSubscription<T> extends Mock
    implements ProviderSubscription<T> {}

void main() {
  late MockWatchTransactions mockWatch;
  late MockSearchTransactions mockSearch;
  late MockFilterTransactions mockFilter;
  late MockDeleteTransaction mockDelete;
  late MockAddTransaction mockAdd;
  late MockUpdateTransaction mockUpdate;
  late MockRef mockRef;

  final testDate = DateTime(2026, 7, 6);
  final testUser = auth.User(
    uid: 'user-123',
    email: 'test@example.com',
    displayName: 'Test',
    photoUrl: '',
    isAnonymous: false,
    isEmailVerified: true,
  );

  final sampleTx = Transaction(
    id: 'tx-1',
    amount: 100.0,
    type: 'expense',
    categoryId: 'cat-1',
    accountId: 'user-123',
    transactionDate: testDate,
    createdAt: testDate,
    updatedAt: testDate,
  );

  setUp(() {
    mockWatch = MockWatchTransactions();
    mockSearch = MockSearchTransactions();
    mockFilter = MockFilterTransactions();
    mockDelete = MockDeleteTransaction();
    mockAdd = MockAddTransaction();
    mockUpdate = MockUpdateTransaction();
    mockRef = MockRef();

    final mockSub = MockProviderSubscription<AuthState>();

    // Stub Ref behaviour to simulate authenticated user authStateProvider
    when(
      () => mockRef.read(authStateProvider),
    ).thenReturn(AuthAuthenticated(testUser));
    when(
      () => mockRef.listen<AuthState>(
        authStateProvider,
        any(),
        fireImmediately: any(named: 'fireImmediately'),
      ),
    ).thenAnswer((invocation) {
      final listener =
          invocation.positionalArguments[1]
              as void Function(AuthState?, AuthState);
      listener(null, AuthAuthenticated(testUser));
      return mockSub;
    });

    registerFallbackValue(sampleTx);
  });

  group('TransactionListViewModel Tests', () {
    test(
      'initializes loading, listens to watchAll and applies filter rules',
      () async {
        when(
          () => mockWatch(any()),
        ).thenAnswer((_) => Stream.value([sampleTx]));
        when(
          () => mockFilter(
            any(),
            categoryId: any(named: 'categoryId'),
            type: any(named: 'type'),
            startDate: any(named: 'startDate'),
            endDate: any(named: 'endDate'),
          ),
        ).thenReturn([sampleTx]);
        when(() => mockSearch(any(), any())).thenReturn([sampleTx]);

        final viewModel = TransactionListViewModel(
          ref: mockRef,
          watchTransactions: mockWatch,
          searchTransactions: mockSearch,
          filterTransactions: mockFilter,
          deleteTransaction: mockDelete,
        );

        // Wait for stream event emission
        await Future<void>.delayed(const Duration(milliseconds: 10));

        expect(viewModel.state.isLoading, false);
        expect(viewModel.state.transactions.length, 1);
        expect(viewModel.state.transactions.first.id, 'tx-1');
      },
    );

    test('setting filters triggers update pipeline', () async {
      when(() => mockWatch(any())).thenAnswer((_) => Stream.value([sampleTx]));
      when(
        () => mockFilter(
          any(),
          categoryId: any(named: 'categoryId'),
          type: any(named: 'type'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenReturn([sampleTx]);
      when(() => mockSearch(any(), any())).thenReturn([sampleTx]);

      final viewModel = TransactionListViewModel(
        ref: mockRef,
        watchTransactions: mockWatch,
        searchTransactions: mockSearch,
        filterTransactions: mockFilter,
        deleteTransaction: mockDelete,
      );

      await Future<void>.delayed(const Duration(milliseconds: 10));

      viewModel.setSearchQuery('Coffee');
      expect(viewModel.state.searchQuery, 'Coffee');
      verify(() => mockSearch(any(), 'Coffee')).called(1);
    });
  });

  group('TransactionFormViewModel Tests', () {
    test('initializes empty in Add Mode', () {
      final viewModel = TransactionFormViewModel(
        ref: mockRef,
        addTransaction: mockAdd,
        updateTransaction: mockUpdate,
        existingTransaction: null,
      );

      expect(viewModel.state.amountInput, '');
      expect(viewModel.state.type, 'expense');
      expect(viewModel.state.categoryId, null);
    });

    test('initializes populated in Edit Mode', () {
      final viewModel = TransactionFormViewModel(
        ref: mockRef,
        addTransaction: mockAdd,
        updateTransaction: mockUpdate,
        existingTransaction: sampleTx,
      );

      expect(viewModel.state.amountInput, '100.0');
      expect(viewModel.state.type, 'expense');
      expect(viewModel.state.categoryId, 'cat-1');
      expect(viewModel.state.notes, null);
    });

    test('validates inputs before saving', () async {
      final viewModel = TransactionFormViewModel(
        ref: mockRef,
        addTransaction: mockAdd,
        updateTransaction: mockUpdate,
        existingTransaction: null,
      );

      // Amount is empty
      await viewModel.save();
      expect(
        viewModel.state.errorMessage,
        'Please enter a valid amount greater than zero.',
      );
      expect(viewModel.state.success, false);

      // Amount valid, category empty
      viewModel.updateAmount('50.0');
      await viewModel.save();
      expect(viewModel.state.errorMessage, 'Please select a category.');
    });

    test('triggers addTransaction usecase on correct entries', () async {
      when(
        () => mockAdd(any()),
      ).thenAnswer((_) async => const Right<TransactionFailure, void>(null));

      final viewModel = TransactionFormViewModel(
        ref: mockRef,
        addTransaction: mockAdd,
        updateTransaction: mockUpdate,
        existingTransaction: null,
      );

      viewModel.updateAmount('120.50');
      viewModel.updateCategory('cat-lunch');
      viewModel.updateNotes('Business lunch');

      await viewModel.save();

      expect(viewModel.state.success, true);
      expect(viewModel.state.errorMessage, null);
      verify(() => mockAdd(any())).called(1);
    });
  });
}
