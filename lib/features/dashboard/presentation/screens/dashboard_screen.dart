import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/app/router/router.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart'
    as domain;
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'package:budgetly/features/dashboard/presentation/providers/dashboard_view_model.dart';
import 'package:budgetly/shared/widgets/amount_display.dart';
import 'package:budgetly/shared/widgets/progress_bar_card.dart';
import 'package:budgetly/shared/widgets/sync_indicator.dart';
import 'package:budgetly/shared/widgets/transaction_row.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  void _showFeaturePlaceholder(BuildContext context, String featureName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$featureName is coming in a future phase!'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(dashboardViewModelProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    final emeraldGreen = const Color(0xFF0CA678);

    // Map categories to ID lookup map
    final categoriesMap = categoriesAsync.maybeWhen(
      data: (list) => <String, domain.Category>{for (final c in list) c.id: c},
      orElse: () => <String, domain.Category>{},
    );

    if (state.isLoading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: emeraldGreen)),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.appTitle ?? 'Budgetly',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        actions: [
          SyncIndicator(status: state.syncStatus),
          IconButton(
            icon: const Icon(Icons.notifications_none_outlined),
            onPressed: () => _showFeaturePlaceholder(context, 'Notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.goNamed(AppRoute.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: state.errorMessage != null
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
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Balance Summary Card
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      color: isDark ? Colors.grey[850] : Colors.white,
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            colors: isDark
                                ? [Colors.grey[850]!, Colors.grey[800]!]
                                : [Colors.white, Colors.grey[50]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Balance',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: theme.hintColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            AmountDisplay(
                              amount: state.balance,
                              type: 'balance',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Quick Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                context.pushNamed(AppRoute.addTransaction),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: emeraldGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.add, size: 20),
                            label: const Text(
                              'Add Tx',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                context.pushNamed(AppRoute.categories),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  theme.brightness == Brightness.dark
                                  ? Colors.white
                                  : Colors.black87,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: BorderSide(color: theme.dividerColor),
                            ),
                            icon: const Icon(Icons.category_outlined, size: 20),
                            label: const Text(
                              'Categories',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Budget Snapshot Section
                    if (state.budgetProgress != null &&
                        state.budgetProgress!.limitAmount > 0) ...[
                      ProgressBarCard(
                        title: 'Monthly Budget Progress',
                        limitAmount: state.budgetProgress!.limitAmount,
                        spentAmount: state.budgetProgress!.spentAmount,
                        progressPercent: state.budgetProgress!.progressPercent,
                      ),
                      const SizedBox(height: 24),
                    ] else ...[
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: theme.dividerColor.withOpacity(0.1),
                          ),
                        ),
                        color: isDark ? Colors.grey[850] : Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Monthly Budget Progress',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No active budget configured for this month.',
                                style: TextStyle(color: theme.hintColor),
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () => _showFeaturePlaceholder(
                                  context,
                                  'Setup Budget',
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: emeraldGreen,
                                  alignment: Alignment.centerLeft,
                                  padding: EdgeInsets.zero,
                                ),
                                child: const Text(
                                  '+ Configure monthly budget limit',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Recent Transactions Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Transactions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showFeaturePlaceholder(
                            context,
                            'Transactions List',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: emeraldGreen,
                          ),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Transactions List
                    if (state.recentTransactions.isEmpty)
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        color: isDark ? Colors.grey[850] : Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 40,
                            horizontal: 20,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 48,
                                color: theme.hintColor.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No transactions logged yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: theme.hintColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Your logged transactions will appear here.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.hintColor.withOpacity(0.8),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        color: isDark ? Colors.grey[850] : Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: state.recentTransactions.length,
                            separatorBuilder: (context, index) => Divider(
                              color: theme.dividerColor.withOpacity(0.1),
                              height: 1,
                            ),
                            itemBuilder: (context, index) {
                              final tx = state.recentTransactions[index];
                              final cat = categoriesMap[tx.categoryId ?? ''];
                              return TransactionRow(
                                transaction: tx,
                                category: cat,
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: emeraldGreen,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => context.pushNamed(AppRoute.addTransaction),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
