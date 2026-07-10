import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/analytics/domain/entities/analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/entities/expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/entities/monthly_analytics.dart';
import 'package:budgetly/features/analytics/domain/entities/cash_flow_summary.dart';
import 'package:budgetly/features/analytics/domain/usecases/get_analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_monthly_analytics.dart';
import 'package:budgetly/features/analytics/domain/usecases/watch_cash_flow_summary.dart';
import 'analytics_providers.dart';
import 'analytics_state.dart';

class AnalyticsViewModel extends StateNotifier<AnalyticsState> {
  final Ref _ref;
  final GetAnalyticsSummary _getSummary;
  final WatchExpenseByCategory _watchCategory;
  final WatchMonthlyAnalytics _watchMonthly;
  final WatchCashFlowSummary _watchCashFlow;

  StreamSubscription<AnalyticsSummary>? _summarySub;
  StreamSubscription<List<ExpenseByCategory>>? _categorySub;
  StreamSubscription<List<MonthlyAnalytics>>? _monthlySub;
  StreamSubscription<CashFlowSummary>? _cashFlowSub;

  String? _currentUserId;

  AnalyticsViewModel({
    required Ref ref,
    required GetAnalyticsSummary getSummary,
    required WatchExpenseByCategory watchCategory,
    required WatchMonthlyAnalytics watchMonthly,
    required WatchCashFlowSummary watchCashFlow,
  }) : _ref = ref,
       _getSummary = getSummary,
       _watchCategory = watchCategory,
       _watchMonthly = watchMonthly,
       _watchCashFlow = watchCashFlow,
       super(AnalyticsState.initial()) {
    _listenToAuth();
    _handleAuthState(ref.read(authStateProvider));
  }

  void _listenToAuth() {
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      _handleAuthState(next);
    });
  }

  void _handleAuthState(AuthState authState) {
    authState.when(
      loading: () => state = state.copyWith(isLoading: true),
      authenticated: (user) {
        if (_currentUserId == user.uid && _summarySub != null) return;
        _currentUserId = user.uid;
        _initForUser(user.uid);
      },
      unauthenticated: () {
        _cancelSubscriptions();
        _currentUserId = null;
        state = AnalyticsState.initial();
      },
      error: (err, _) {
        _cancelSubscriptions();
        _currentUserId = null;
        state = state.copyWith(isLoading: false, errorMessage: err.toString());
      },
    );
  }

  void _initForUser(String userId) {
    _cancelSubscriptions();
    _subscribeForPeriod(userId, state.startDate, state.endDate);
  }

  void _subscribeForPeriod(String userId, DateTime start, DateTime end) {
    state = state.copyWith(isLoading: true, clearError: true);

    _summarySub = _getSummary(userId: userId, start: start, end: end).listen((
      summary,
    ) {
      state = state.copyWith(summary: summary, isLoading: false);
    }, onError: _handleError);

    _categorySub = _watchCategory(userId: userId, start: start, end: end)
        .listen((list) {
          state = state.copyWith(expenseByCategory: list);
        }, onError: _handleError);

    _monthlySub = _watchMonthly(userId: userId, start: start, end: end).listen((
      list,
    ) {
      state = state.copyWith(monthlyTrend: list);
    }, onError: _handleError);

    _cashFlowSub = _watchCashFlow(userId: userId, start: start, end: end)
        .listen((cashFlow) {
          state = state.copyWith(cashFlow: cashFlow);
        }, onError: _handleError);
  }

  void updateFilter(
    AnalyticsPeriodFilter filter, {
    DateTime? start,
    DateTime? end,
  }) {
    if (_currentUserId == null) return;

    final range = _calculateDateRange(
      filter,
      customStart: start,
      customEnd: end,
    );
    final nextStart = range['start']!;
    final nextEnd = range['end']!;

    state = state.copyWith(
      selectedFilter: filter,
      startDate: nextStart,
      endDate: nextEnd,
    );

    _initForUser(_currentUserId!);
  }

  Map<String, DateTime> _calculateDateRange(
    AnalyticsPeriodFilter filter, {
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    final now = DateTime.now();
    DateTime start;
    DateTime end;

    switch (filter) {
      case AnalyticsPeriodFilter.today:
        start = DateTime(now.year, now.month, now.day);
        end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case AnalyticsPeriodFilter.thisWeek:
        final daysToMonday = now.weekday - 1;
        start = DateTime(now.year, now.month, now.day - daysToMonday);
        end = DateTime(start.year, start.month, start.day + 6, 23, 59, 59);
        break;
      case AnalyticsPeriodFilter.thisMonth:
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        break;
      case AnalyticsPeriodFilter.lastMonth:
        start = DateTime(now.year, now.month - 1, 1);
        end = DateTime(now.year, now.month, 0, 23, 59, 59);
        break;
      case AnalyticsPeriodFilter.last3Months:
        start = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 90));
        end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case AnalyticsPeriodFilter.last6Months:
        start = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 180));
        end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        break;
      case AnalyticsPeriodFilter.thisYear:
        start = DateTime(now.year, 1, 1);
        end = DateTime(now.year, 12, 31, 23, 59, 59);
        break;
      case AnalyticsPeriodFilter.custom:
        start = customStart ?? DateTime(now.year, now.month, 1);
        end = customEnd ?? DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        break;
    }

    return {'start': start, 'end': end};
  }

  void _handleError(dynamic err) {
    state = state.copyWith(errorMessage: err.toString(), isLoading: false);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void _cancelSubscriptions() {
    _summarySub?.cancel();
    _categorySub?.cancel();
    _monthlySub?.cancel();
    _cashFlowSub?.cancel();

    _summarySub = null;
    _categorySub = null;
    _monthlySub = null;
    _cashFlowSub = null;
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}

final analyticsViewModelProvider =
    StateNotifierProvider<AnalyticsViewModel, AnalyticsState>((ref) {
      return AnalyticsViewModel(
        ref: ref,
        getSummary: ref.watch(getAnalyticsSummaryProvider),
        watchCategory: ref.watch(watchExpenseByCategoryProvider),
        watchMonthly: ref.watch(watchMonthlyAnalyticsProvider),
        watchCashFlow: ref.watch(watchCashFlowSummaryProvider),
      );
    });
