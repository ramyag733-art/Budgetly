import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:budgetly/features/transactions/domain/usecases/filter_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/search_transactions.dart';
import 'package:budgetly/features/transactions/domain/usecases/watch_transactions.dart';
import 'package:budgetly/features/transactions/presentation/providers/transactions_providers.dart';
import 'transaction_list_state.dart';

class TransactionListViewModel extends StateNotifier<TransactionListState> {
  final Ref _ref;
  final WatchTransactions _watchTransactions;
  final SearchTransactions _searchTransactions;
  final FilterTransactions _filterTransactions;
  final DeleteTransaction _deleteTransaction;

  StreamSubscription<List<Transaction>>? _transactionsSub;
  List<Transaction> _rawTransactions = [];

  TransactionListViewModel({
    required Ref ref,
    required WatchTransactions watchTransactions,
    required SearchTransactions searchTransactions,
    required FilterTransactions filterTransactions,
    required DeleteTransaction deleteTransaction,
  }) : _ref = ref,
       _watchTransactions = watchTransactions,
       _searchTransactions = searchTransactions,
       _filterTransactions = filterTransactions,
       _deleteTransaction = deleteTransaction,
       super(TransactionListState.initial()) {
    _listenToAuth();
  }

  void _listenToAuth() {
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      next.when(
        loading: () {
          state = state.copyWith(isLoading: true);
        },
        authenticated: (user) {
          _initForUser(user.uid);
        },
        unauthenticated: () {
          _cancelSubscriptions();
          state = TransactionListState.initial();
        },
        error: (err, _) {
          _cancelSubscriptions();
          state = state.copyWith(
            isLoading: false,
            errorMessage: err.toString(),
          );
        },
      );
    }, fireImmediately: true);
  }

  void _initForUser(String userId) {
    state = state.copyWith(isLoading: true, errorMessage: null);
    _cancelSubscriptions();

    _transactionsSub = _watchTransactions(userId).listen(
      (txs) {
        _rawTransactions = txs;
        _applyFiltersAndSearch();
      },
      onError: (Object err) {
        state = state.copyWith(errorMessage: err.toString(), isLoading: false);
      },
    );
  }

  void refresh() {
    final authState = _ref.read(authStateProvider);
    authState.when(
      loading: () {},
      authenticated: (user) => _initForUser(user.uid),
      unauthenticated: () {},
      error: (_, __) {},
    );
  }

  void _applyFiltersAndSearch() {
    var filtered = _filterTransactions(
      _rawTransactions,
      categoryId: state.categoryIdFilter,
      type: state.typeFilter,
      startDate: state.startDate,
      endDate: state.endDate,
    );

    var searched = _searchTransactions(filtered, state.searchQuery);

    state = state.copyWith(transactions: searched, isLoading: false);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFiltersAndSearch();
  }

  void setTypeFilter(String? type) {
    state = state.copyWith(typeFilter: type);
    _applyFiltersAndSearch();
  }

  void setCategoryFilter(String? categoryId) {
    state = state.copyWith(categoryIdFilter: categoryId);
    _applyFiltersAndSearch();
  }

  void setDateRange(DateTime? start, DateTime? end) {
    state = state.copyWith(startDate: start, endDate: end);
    _applyFiltersAndSearch();
  }

  void clearFilters() {
    state = state.copyWith(
      searchQuery: '',
      categoryIdFilter: null,
      typeFilter: null,
      startDate: null,
      endDate: null,
    );
    _applyFiltersAndSearch();
  }

  Future<void> deleteTx(String id) async {
    final result = await _deleteTransaction(id);
    result.fold((failure) {
      state = state.copyWith(errorMessage: failure.message);
    }, (_) {});
  }

  void _cancelSubscriptions() {
    _transactionsSub?.cancel();
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }
}

final transactionListViewModelProvider =
    StateNotifierProvider<TransactionListViewModel, TransactionListState>((
      ref,
    ) {
      return TransactionListViewModel(
        ref: ref,
        watchTransactions: ref.watch(watchTransactionsProvider),
        searchTransactions: ref.watch(searchTransactionsProvider),
        filterTransactions: ref.watch(filterTransactionsProvider),
        deleteTransaction: ref.watch(deleteTransactionProvider),
      );
    });
