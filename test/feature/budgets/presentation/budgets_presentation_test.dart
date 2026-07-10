import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as auth;
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart';
import 'package:budgetly/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:budgetly/features/budgets/domain/usecases/add_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/delete_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/update_budget.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budgets_with_progress.dart';
import 'package:budgetly/features/budgets/presentation/providers/budget_form_view_model.dart';
import 'package:budgetly/features/budgets/presentation/providers/budget_list_view_model.dart';
import 'package:budgetly/features/budgets/presentation/providers/budgets_providers.dart';
import 'package:budgetly/features/categories/domain/repositories/categories_repository.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';

class MockBudgetsRepository extends Mock implements BudgetsRepository {}

class MockRef extends Mock implements Ref {}

class MockProviderSubscription<T> extends Mock
    implements ProviderSubscription<T> {}

final _testUser = auth.User(
  uid: 'u-1',
  email: 'test@example.com',
  isAnonymous: false,
  isEmailVerified: true,
);

final _baseBudget = Budget(
  id: 'b-1',
  userId: 'u-1',
  categoryId: 'cat-1',
  amount: 250.0,
  periodMonth: 7,
  periodYear: 2026,
  updatedAt: DateTime(2026, 7, 1),
);

void main() {
  late MockBudgetsRepository mockRepo;
  late MockRef mockRef;

  setUp(() {
    mockRepo = MockBudgetsRepository();
    mockRef = MockRef();

    registerFallbackValue(_baseBudget);

    final mockSub = MockProviderSubscription<AuthState>();

    when(
      () => mockRef.read(authStateProvider),
    ).thenReturn(AuthAuthenticated(_testUser));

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
      listener(null, AuthAuthenticated(_testUser));
      return mockSub;
    });

    when(() => mockRef.read(budgetsRepositoryProvider)).thenReturn(mockRepo);
  });

  group('BudgetListViewModel Tests', () {
    test('initializes state and streams list details on auth', () async {
      final progressItem = BudgetProgressItem(
        budget: _baseBudget,
        categoryName: 'Food',
        spentAmount: 100.0,
        progressPercent: 0.4,
      );

      final mockWatch = WatchBudgetsWithProgress(
        budgetsRepository: mockRepo,
        categoriesRepository: MockCategoriesRepository(), // dummy stub
        transactionsRepository: MockTransactionsRepository(), // dummy stub
      );

      // Create a direct mock of WatchBudgetsWithProgress instead to bypass actual repositories in use case
      final mockWatchWithProgress = _MockWatchBudgetsWithProgress();
      when(
        () => mockWatchWithProgress.call(any(), any(), any()),
      ).thenAnswer((_) => Stream.value([progressItem]));

      final vm = BudgetListViewModel(
        ref: mockRef,
        watchBudgetsWithProgress: mockWatchWithProgress,
        deleteBudget: DeleteBudget(mockRepo),
        addBudget: AddBudget(mockRepo),
      );

      // Allow microtask queue to run authentication listener logic
      await Future.delayed(Duration.zero);

      expect(vm.state.isLoading, false);
      expect(vm.state.budgetItems.length, 1);
      expect(vm.state.budgetItems.first.spentAmount, 100.0);
    });

    test('period increments nextMonth / decrements previousMonth', () async {
      final mockWatchWithProgress = _MockWatchBudgetsWithProgress();
      when(
        () => mockWatchWithProgress.call(any(), any(), any()),
      ).thenAnswer((_) => const Stream.empty());

      final vm = BudgetListViewModel(
        ref: mockRef,
        watchBudgetsWithProgress: mockWatchWithProgress,
        deleteBudget: DeleteBudget(mockRepo),
        addBudget: AddBudget(mockRepo),
      );

      await Future.delayed(Duration.zero);

      final initialMonth = vm.state.selectedMonth;
      vm.nextMonth();
      expect(vm.state.selectedMonth, (initialMonth % 12) + 1);

      vm.previousMonth();
      expect(vm.state.selectedMonth, initialMonth);
    });
  });

  group('BudgetFormViewModel Tests', () {
    test('initializes in create mode and saves valid data', () async {
      when(
        () => mockRepo.setBudget(any()),
      ).thenAnswer((_) async => const Right(null));

      final vm = BudgetFormViewModel(
        ref: mockRef,
        addBudget: AddBudget(mockRepo),
        updateBudget: UpdateBudget(mockRepo),
        existingBudget: null,
        defaultMonth: 7,
        defaultYear: 2026,
      );

      expect(vm.state.amount, '');
      expect(vm.state.categoryId, isNull);

      vm.updateAmount('450.50');
      vm.updateCategory('cat-food');

      await vm.save();

      expect(vm.state.success, true);
      expect(vm.state.isSaving, false);
      verify(() => mockRepo.setBudget(any())).called(1);
    });
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Test fakes and mocks
// ─────────────────────────────────────────────────────────────────────────────

class _MockWatchBudgetsWithProgress extends Mock
    implements WatchBudgetsWithProgress {}

class MockCategoriesRepository extends Mock implements CategoriesRepository {}

class MockTransactionsRepository extends Mock
    implements TransactionsRepository {}
