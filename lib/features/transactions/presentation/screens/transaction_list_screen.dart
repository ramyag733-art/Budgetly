import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/app/router/router.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart'
    as domain;
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/presentation/providers/transaction_list_view_model.dart';
import 'package:budgetly/shared/widgets/amount_display.dart';
import 'package:budgetly/shared/widgets/transaction_row.dart';
import 'transaction_details_bottom_sheet.dart';

class TransactionListScreen extends ConsumerStatefulWidget {
  const TransactionListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<TransactionListScreen> createState() =>
      _TransactionListScreenState();
}

class _TransactionListScreenState extends ConsumerState<TransactionListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, List<Transaction>> _groupTransactions(List<Transaction> list) {
    final Map<String, List<Transaction>> groups = {};
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final yesterdayStr = DateFormat(
      'yyyy-MM-dd',
    ).format(DateTime.now().subtract(const Duration(days: 1)));

    for (final tx in list) {
      final dateStr = DateFormat('yyyy-MM-dd').format(tx.transactionDate);
      String header;
      if (dateStr == todayStr) {
        header = 'Today';
      } else if (dateStr == yesterdayStr) {
        header = 'Yesterday';
      } else {
        header = DateFormat('MMMM dd, yyyy').format(tx.transactionDate);
      }

      groups.putIfAbsent(header, () => []).add(tx);
    }
    return groups;
  }

  double _calculateDailyNet(List<Transaction> list) {
    double total = 0;
    for (final tx in list) {
      if (tx.type == 'income') {
        total += tx.amount;
      } else {
        total -= tx.amount;
      }
    }
    return total;
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final state = ref.read(transactionListViewModelProvider);
    final initialRange = state.startDate != null && state.endDate != null
        ? DateTimeRange(start: state.startDate!, end: state.endDate!)
        : null;

    final pickedRange = await showDateRangePicker(
      context: context,
      initialDateRange: initialRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: const Color(0xFF0CA678)),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange != null) {
      ref
          .read(transactionListViewModelProvider.notifier)
          .setDateRange(pickedRange.start, pickedRange.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(transactionListViewModelProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    final emeraldGreen = const Color(0xFF0CA678);

    final categories = categoriesAsync.maybeWhen(
      data: (list) => list,
      orElse: () => <domain.Category>[],
    );

    final categoriesMap = categoriesAsync.maybeWhen(
      data: (list) => <String, domain.Category>{for (final c in list) c.id: c},
      orElse: () => <String, domain.Category>{},
    );

    final groupedTxs = _groupTransactions(state.transactions);

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.transactionsTitle ?? 'Transactions',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range_outlined),
            onPressed: () => _selectDateRange(context),
            tooltip: 'Filter Date Range',
          ),
          if (state.typeFilter != null ||
              state.categoryIdFilter != null ||
              state.startDate != null ||
              state.searchQuery.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.filter_alt_off_outlined),
              onPressed: () {
                _searchController.clear();
                ref
                    .read(transactionListViewModelProvider.notifier)
                    .clearFilters();
              },
              tooltip: 'Clear Filters',
            ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                ref
                    .read(transactionListViewModelProvider.notifier)
                    .setSearchQuery(value);
              },
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(transactionListViewModelProvider.notifier)
                              .setSearchQuery('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? Colors.grey[850] : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: theme.dividerColor.withOpacity(0.1),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: theme.dividerColor.withOpacity(0.1),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: emeraldGreen),
                ),
              ),
            ),
          ),

          // Filters row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 4.0,
            ),
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                // Type Filter Chips
                FilterChip(
                  label: const Text('All'),
                  selected: state.typeFilter == null,
                  onSelected: (_) => ref
                      .read(transactionListViewModelProvider.notifier)
                      .setTypeFilter(null),
                  selectedColor: emeraldGreen.withOpacity(0.2),
                  checkmarkColor: emeraldGreen,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Income'),
                  selected: state.typeFilter == 'income',
                  onSelected: (_) => ref
                      .read(transactionListViewModelProvider.notifier)
                      .setTypeFilter('income'),
                  selectedColor: emeraldGreen.withOpacity(0.2),
                  checkmarkColor: emeraldGreen,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Expense'),
                  selected: state.typeFilter == 'expense',
                  onSelected: (_) => ref
                      .read(transactionListViewModelProvider.notifier)
                      .setTypeFilter('expense'),
                  selectedColor: emeraldGreen.withOpacity(0.2),
                  checkmarkColor: emeraldGreen,
                ),
                const SizedBox(width: 8),

                // Category Filter Dropdown
                if (categories.isNotEmpty) ...[
                  DropdownButton<String?>(
                    value: state.categoryIdFilter,
                    hint: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text('Category', style: TextStyle(fontSize: 14)),
                    ),
                    underline: Container(),
                    onChanged: (catId) {
                      ref
                          .read(transactionListViewModelProvider.notifier)
                          .setCategoryFilter(catId);
                    },
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text('All Categories'),
                        ),
                      ),
                      ...categories.map(
                        (cat) => DropdownMenuItem<String?>(
                          value: cat.id,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
                            child: Text(cat.name),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Transactions Stream Content
          Expanded(
            child: state.isLoading
                ? Center(child: CircularProgressIndicator(color: emeraldGreen))
                : state.errorMessage != null
                ? Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: theme.colorScheme.error,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : state.transactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: theme.hintColor.withOpacity(0.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No transactions found',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.hintColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search queries or filters.',
                          style: TextStyle(
                            color: theme.hintColor.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: emeraldGreen,
                    onRefresh: () async {
                      ref
                          .read(transactionListViewModelProvider.notifier)
                          .refresh();
                    },
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.all(16),
                      itemCount: groupedTxs.keys.length,
                      itemBuilder: (context, index) {
                        final dateHeader = groupedTxs.keys.elementAt(index);
                        final txList = groupedTxs[dateHeader]!;
                        final dailyNet = _calculateDailyNet(txList);

                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: theme.dividerColor.withOpacity(0.05),
                            ),
                          ),
                          color: isDark ? Colors.grey[850] : Colors.white,
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Header
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      dateHeader,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    AmountDisplay(
                                      amount: dailyNet,
                                      type: 'balance',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Divider(
                                  color: theme.dividerColor.withOpacity(0.08),
                                ),
                                // List
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: txList.length,
                                  separatorBuilder: (context, idx) => Divider(
                                    color: theme.dividerColor.withOpacity(0.05),
                                    height: 1,
                                  ),
                                  itemBuilder: (context, idx) {
                                    final tx = txList[idx];
                                    final cat =
                                        categoriesMap[tx.categoryId ?? ''];
                                    return InkWell(
                                      onTap: () {
                                        TransactionDetailsBottomSheet.show(
                                          context,
                                          tx,
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(8),
                                      child: TransactionRow(
                                        transaction: tx,
                                        category: cat,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: emeraldGreen,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () {
          context.pushNamed(AppRoute.addTransaction);
        },
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
