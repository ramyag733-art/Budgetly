import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/analytics/domain/entities/analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/entities/expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/entities/income_expense_trend.dart';
import 'package:budgetly/features/analytics/domain/entities/monthly_analytics.dart';
import 'package:budgetly/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:budgetly/features/analytics/domain/usecases/get_analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_cash_flow_summary.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_income_expense_trend.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_monthly_analytics.dart';

class MockAnalyticsRepository extends Mock implements AnalyticsRepository {}

void main() {
  late MockAnalyticsRepository repository;
  late GetAnalyticsSummary getAnalyticsSummary;
  late WatchExpenseByCategory watchExpenseByCategory;
  late WatchIncomeExpenseTrend watchIncomeExpenseTrend;
  late WatchMonthlyAnalytics watchMonthlyAnalytics;
  late WatchCashFlowSummary watchCashFlowSummary;

  final testDate = DateTime(2026, 7, 7);
  const testUserId = 'user-1';

  final validSummary = const AnalyticsSummary(
    totalIncome: 5000.0,
    totalExpense: 3200.0,
    savings: 1800.0,
    netBalance: 1800.0,
    highestSpendingCategory: 'Food',
    highestIncomeCategory: 'Salary',
  );

  final validExpense = const ExpenseByCategory(
    categoryId: 'c-1',
    categoryName: 'Food',
    categoryColor: '0xFF123456',
    categoryIcon: 'food',
    amount: 350.0,
    percentage: 0.35,
  );

  final validTrend = IncomeExpenseTrend(
    date: testDate,
    income: 1000.0,
    expense: 650.0,
  );

  final validMonthly = const MonthlyAnalytics(
    monthName: 'July',
    income: 5000.0,
    expense: 3200.0,
    savings: 1800.0,
  );

  setUp(() {
    repository = MockAnalyticsRepository();
    getAnalyticsSummary = GetAnalyticsSummary(repository);
    watchExpenseByCategory = WatchExpenseByCategory(repository);
    watchIncomeExpenseTrend = WatchIncomeExpenseTrend(repository);
    watchMonthlyAnalytics = WatchMonthlyAnalytics(repository);
    watchCashFlowSummary = WatchCashFlowSummary(repository);

    // Stubs
    when(
      () => repository.watchSummary(any(), any(), any()),
    ).thenAnswer((_) => Stream.value(validSummary));
    when(
      () => repository.watchExpenseByCategory(any(), any(), any()),
    ).thenAnswer((_) => Stream.value([validExpense]));
    when(
      () => repository.watchIncomeExpenseTrend(any(), any(), any()),
    ).thenAnswer((_) => Stream.value([validTrend]));
    when(
      () => repository.watchMonthlyAnalytics(any(), any(), any()),
    ).thenAnswer((_) => Stream.value([validMonthly]));
  });

  group('Analytics Domain Use Cases Tests', () {
    test('GetAnalyticsSummary calls repository.watchSummary', () async {
      final stream = getAnalyticsSummary(
        userId: testUserId,
        start: testDate,
        end: testDate,
      );
      final result = await stream.first;

      expect(result, validSummary);
      verify(
        () => repository.watchSummary(testUserId, testDate, testDate),
      ).called(1);
    });

    test(
      'WatchExpenseByCategory calls repository.watchExpenseByCategory',
      () async {
        final stream = watchExpenseByCategory(
          userId: testUserId,
          start: testDate,
          end: testDate,
        );
        final result = await stream.first;

        expect(result.first, validExpense);
      },
    );

    test(
      'WatchIncomeExpenseTrend calls repository.watchIncomeExpenseTrend',
      () async {
        final stream = watchIncomeExpenseTrend(
          userId: testUserId,
          start: testDate,
          end: testDate,
        );
        final result = await stream.first;

        expect(result.first, validTrend);
      },
    );

    test('WatchMonthlyAnalytics delegates to repository', () async {
      final stream = watchMonthlyAnalytics(
        userId: testUserId,
        start: testDate,
        end: testDate,
      );
      final result = await stream.first;

      expect(result.first, validMonthly);
    });

    test(
      'WatchCashFlowSummary combines trend and category streams reactively',
      () async {
        final stream = watchCashFlowSummary(
          userId: testUserId,
          start: testDate,
          end: testDate,
        );
        final result = await stream.first;

        expect(result.trend.first, validTrend);
        expect(result.byCategory.first, validExpense);
      },
    );
  });
}
