import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/app/router/router.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budgets_with_progress.dart';
import 'package:budgetly/features/budgets/presentation/providers/budget_list_view_model.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/presentation/providers/transactions_providers.dart';
import 'package:budgetly/shared/widgets/amount_display.dart';
import 'package:budgetly/shared/widgets/transaction_row.dart';

class BudgetDetailsBottomSheet extends ConsumerWidget {
  final BudgetProgressItem item;
  final int month;
  final int year;

  const BudgetDetailsBottomSheet({
    Key? key,
    required this.item,
    required this.month,
    required this.year,
  }) : super(key: key);

  static void show(
    BuildContext context,
    BudgetProgressItem item,
    int month,
    int year,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) =>
          BudgetDetailsBottomSheet(item: item, month: month, year: year),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final name = item.categoryName ?? 'Overall';
    final amount = item.budget.amount;
    final spent = item.spentAmount;
    final remaining = amount - spent;
    final percent = item.progressPercent;
    final isOver = remaining < 0;

    // Get matching category transactions for the active period
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final List<Transaction> filteredTxs = transactionsAsync
        .maybeWhen<List<Transaction>>(
          data: (List<Transaction> list) {
            return list.where((tx) {
              final isSamePeriod =
                  tx.transactionDate.month == month &&
                  tx.transactionDate.year == year;
              if (!isSamePeriod || tx.isDeleted || tx.type != 'expense') {
                return false;
              }
              if (item.budget.categoryId == null) {
                return true; // Overall budget matches all expenses
              }
              return tx.categoryId == item.budget.categoryId;
            }).toList();
          },
          orElse: () => const [],
        );

    Color progressColor;
    if (percent < 0.8) {
      progressColor = const Color(0xFF0CA678);
    } else if (percent < 1.0) {
      progressColor = const Color(0xFFF59F00);
    } else {
      progressColor = const Color(0xFFE03131);
    }

    final periodStr = DateFormat('MMMM yyyy').format(DateTime(year, month));

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pull bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[700] : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header info
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Budget Details for $periodStr',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () {
                          Navigator.of(context).pop();
                          context.pushNamed(
                            AppRoute
                                .budgets, // GoRouter config will lead to edit screen
                            extra: item.budget,
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Budget'),
                              content: const Text(
                                'Are you sure you want to delete this budget?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              ref
                                  .read(budgetListViewModelProvider.notifier)
                                  .removeBudget(item.budget.id);
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Statistics block
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                elevation: 0,
                color: isDark ? Colors.grey[850] : Colors.grey[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatColumn(
                        label: 'Limit',
                        amount: amount,
                        amountColor: isDark ? Colors.white : Colors.black87,
                      ),
                      _VerticalDivider(),
                      _StatColumn(
                        label: 'Spent',
                        amount: spent,
                        amountColor: progressColor,
                      ),
                      _VerticalDivider(),
                      _StatColumn(
                        label: isOver ? 'Over' : 'Remaining',
                        amount: remaining.abs(),
                        amountColor: isOver
                            ? const Color(0xFFE03131)
                            : const Color(0xFF0CA678),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Transactions label
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
              child: Text(
                'RELATED TRANSACTIONS (${filteredTxs.length})',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: theme.hintColor,
                  letterSpacing: 1.1,
                ),
              ),
            ),

            // Transactions list
            Expanded(
              child: filteredTxs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 40,
                            color: theme.hintColor.withOpacity(0.5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No transactions in this period',
                            style: TextStyle(
                              color: theme.hintColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredTxs.length,
                      itemBuilder: (context, index) {
                        final tx = filteredTxs[index];
                        return InkWell(
                          onTap: () {
                            Navigator.of(context).pop(); // Close detail sheet
                            context.pushNamed(
                              AppRoute.editTransaction,
                              extra: tx,
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: TransactionRow(
                            transaction: tx,
                            category:
                                null, // Let widget handle resolving inside
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final double amount;
  final Color amountColor;

  const _StatColumn({
    required this.label,
    required this.amount,
    required this.amountColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            color: theme.hintColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        AmountDisplay(
          amount: amount,
          type: 'balance',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: amountColor,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 1,
      height: 36,
      color: theme.dividerColor.withOpacity(0.12),
    );
  }
}
