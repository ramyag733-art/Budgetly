import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as auth;
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_repository_provider.dart';
import 'package:budgetly/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:budgetly/features/analytics/domain/entities/analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/entities/expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/entities/income_expense_trend.dart';
import 'package:budgetly/features/analytics/domain/entities/monthly_analytics.dart';
import 'package:budgetly/features/analytics/domain/entities/cash_flow_summary.dart';
import 'package:budgetly/features/analytics/domain/usecases/get_analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_income_expense_trend.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_monthly_analytics.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_cash_flow_summary.dart';
import 'package:budgetly/features/analytics/presentation/providers/analytics_view_model.dart';
import 'package:budgetly/features/analytics/presentation/providers/analytics_state.dart';
import 'package:budgetly/features/analytics/presentation/providers/analytics_providers.dart';

// Mocks
class MockGetAnalyticsSummary extends Mock implements GetAnalyticsSummary {}

class MockWatchExpenseByCategory extends Mock
    implements WatchExpenseByCategory {}

class MockWatchIncomeExpenseTrend extends Mock
    implements WatchIncomeExpenseTrend {}

class MockWatchMonthlyAnalytics extends Mock implements WatchMonthlyAnalytics {}

class MockWatchCashFlowSummary extends Mock implements WatchCashFlowSummary {}

class MockAuthenticationRepository extends Mock
    implements AuthenticationRepository {}

class MockUser extends Mock implements auth.User {}

class FakeAuthNotifier extends AuthNotifier {
  FakeAuthNotifier(AuthenticationRepository repository, AuthState initialState)
    : super(repository) {
    state = initialState;
  }

  @override
  void _init() {}
}

void main() {
  late MockGetAnalyticsSummary getSummary;
  late MockWatchExpenseByCategory watchCategory;
  late MockWatchIncomeExpenseTrend watchTrend;
  late MockWatchMonthlyAnalytics watchMonthly;
  late MockWatchCashFlowSummary watchCashFlow;
  late MockAuthenticationRepository authRepository;
  late MockUser mockUser;

  final testDate = DateTime(2026, 7, 7);

  final validSummary = const AnalyticsSummary(
    totalIncome: 1000.0,
    totalExpense: 600.0,
    savings: 400.0,
    netBalance: 400.0,
  );

  final validExpense = const ExpenseByCategory(
    categoryId: 'c-1',
    categoryName: 'Food',
    categoryColor: '0xFF123456',
    categoryIcon: 'food',
    amount: 150.0,
    percentage: 0.25,
  );

  final validTrend = IncomeExpenseTrend(
    date: testDate,
    income: 200.0,
    expense: 150.0,
  );

  final validMonthly = const MonthlyAnalytics(
    monthName: 'Jul',
    income: 1000.0,
    expense: 600.0,
    savings: 400.0,
  );

  setUp(() {
    getSummary = MockGetAnalyticsSummary();
    watchCategory = MockWatchExpenseByCategory();
    watchTrend = MockWatchIncomeExpenseTrend();
    watchMonthly = MockWatchMonthlyAnalytics();
    watchCashFlow = MockWatchCashFlowSummary();
    authRepository = MockAuthenticationRepository();
    mockUser = MockUser();

    when(() => mockUser.uid).thenReturn('user-123');
    when(
      () => authRepository.authStateChanges(),
    ).thenAnswer((_) => Stream.value(mockUser));

    // Stubs
    when(
      () => getSummary(
        userId: any(named: 'userId'),
        start: any(named: 'start'),
        end: any(named: 'end'),
      ),
    ).thenAnswer((_) => Stream.value(validSummary));

    when(
      () => watchCategory(
        userId: any(named: 'userId'),
        start: any(named: 'start'),
        end: any(named: 'end'),
      ),
    ).thenAnswer((_) => Stream.value([validExpense]));

    when(
      () => watchMonthly(
        userId: any(named: 'userId'),
        start: any(named: 'start'),
        end: any(named: 'end'),
      ),
    ).thenAnswer((_) => Stream.value([validMonthly]));

    when(
      () => watchCashFlow(
        userId: any(named: 'userId'),
        start: any(named: 'start'),
        end: any(named: 'end'),
      ),
    ).thenAnswer(
      (_) => Stream.value(
        CashFlowSummary(trend: [validTrend], byCategory: [validExpense]),
      ),
    );
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        authStateProvider.overrideWith(
          (ref) =>
              FakeAuthNotifier(authRepository, AuthAuthenticated(mockUser)),
        ),
        getAnalyticsSummaryProvider.overrideWithValue(getSummary),
        watchExpenseByCategoryProvider.overrideWithValue(watchCategory),
        watchMonthlyAnalyticsProvider.overrideWithValue(watchMonthly),
        watchCashFlowSummaryProvider.overrideWithValue(watchCashFlow),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('AnalyticsViewModel Tests', () {
    test('initializes and listens to analytics streams on setup', () async {
      final container = createContainer();
      // Instantiate
      container.read(analyticsViewModelProvider);
      await Future.delayed(Duration.zero);

      final state = container.read(analyticsViewModelProvider);

      expect(state.isLoading, false);
      expect(state.summary, validSummary);
      expect(state.expenseByCategory.first, validExpense);
      expect(state.monthlyTrend.first, validMonthly);
      expect(state.cashFlow?.trend.first, validTrend);
    });

    test(
      'updating date filters changes period boundary calculations',
      () async {
        final container = createContainer();
        final vm = container.read(analyticsViewModelProvider.notifier);
        await Future.delayed(Duration.zero);

        // Trigger week filter switch
        vm.updateFilter(AnalyticsPeriodFilter.thisWeek);
        await Future.delayed(Duration.zero);

        final state = container.read(analyticsViewModelProvider);
        expect(state.selectedFilter, AnalyticsPeriodFilter.thisWeek);

        // Verify start date was set to Monday of the week
        final now = DateTime.now();
        final daysToMonday = now.weekday - 1;
        final expectedStart = DateTime(
          now.year,
          now.month,
          now.day - daysToMonday,
        );

        expect(state.startDate.day, expectedStart.day);
        expect(state.startDate.month, expectedStart.month);
      },
    );
  });
}
