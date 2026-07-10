import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/app/router/router.dart';
import 'package:budgetly/features/budgets/presentation/providers/budget_list_view_model.dart';
import 'package:budgetly/features/budgets/presentation/widgets/budget_summary_card.dart';
import 'package:budgetly/features/budgets/presentation/widgets/budget_warning_banner.dart';
import 'package:budgetly/features/budgets/presentation/widgets/budget_progress_card.dart';

class BudgetOverviewScreen extends ConsumerWidget {
  const BudgetOverviewScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(budgetListViewModelProvider);
    final vm = ref.read(budgetListViewModelProvider.notifier);

    const emeraldGreen = Color(0xFF0CA678);

    // Sum limits and spent amounts
    // Note: b.categoryId == null is overall budget, others are category budgets.
    final categoryBudgets = state.budgetItems
        .where((item) => item.budget.categoryId != null)
        .toList();

    final overallItem = state.budgetItems
        .where((item) => item.budget.categoryId == null)
        .firstOrNull;

    // Total limit: category budget limits summed up, or overall limit if no category budgets exist
    final double totalLimit = overallItem != null
        ? overallItem.budget.amount
        : categoryBudgets.fold<double>(0.0, (sum, i) => sum + i.budget.amount);

    final double totalSpent = overallItem != null
        ? overallItem.spentAmount
        : categoryBudgets.fold<double>(0.0, (sum, i) => sum + i.spentAmount);

    // Warn / Over category names lists
    final warningCategories = <String>[];
    final overCategories = <String>[];

    for (final item in state.budgetItems) {
      final name = item.categoryName ?? 'Overall';
      if (item.progressPercent >= 1.0) {
        overCategories.add(name);
      } else if (item.progressPercent >= 0.8) {
        warningCategories.add(name);
      }
    }

    final dateStr = DateFormat(
      'MMMM yyyy',
    ).format(DateTime(state.selectedYear, state.selectedMonth));

    // Show undo-delete SnackBar
    ref.listen<Object?>(
      budgetListViewModelProvider.select((s) => s.lastDeleted),
      (prev, lastDeleted) {
        if (lastDeleted != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Budget deleted'),
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: 'UNDO',
                textColor: emeraldGreen,
                onPressed: () => vm.undoDelete(),
              ),
            ),
          );
        }
      },
    );

    // Show error SnackBar
    ref.listen<String?>(
      budgetListViewModelProvider.select((s) => s.errorMessage),
      (prev, err) {
        if (err != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(err),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFFE03131),
            ),
          );
          vm.clearError();
        }
      },
    );

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.budgetsTitle ?? 'Budgets',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top tab toggle switcher
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: isDark ? Colors.grey[900] : Colors.white,
              child: Center(
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(
                      value: 0,
                      label: Text('Budgets'),
                      icon: Icon(Icons.pie_chart_outline),
                    ),
                    ButtonSegment(
                      value: 1,
                      label: Text('Goals'),
                      icon: Icon(Icons.savings_outlined),
                    ),
                  ],
                  selected: const {0},
                  onSelectionChanged: (set) {
                    if (set.first == 1) {
                      context.goNamed(AppRoute.goals);
                    }
                  },
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: emeraldGreen.withOpacity(0.16),
                    selectedForegroundColor: emeraldGreen,
                  ),
                ),
              ),
            ),

            // Calendar switcher bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: isDark ? Colors.grey[900] : Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: vm.previousMonth,
                  ),
                  Text(
                    dateStr,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: vm.nextMonth,
                  ),
                ],
              ),
            ),

            Expanded(
              child: state.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: emeraldGreen),
                    )
                  : RefreshIndicator(
                      onRefresh: () async =>
                          vm.clearError(), // triggers refresh via providers
                      color: emeraldGreen,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Warnings Banner
                            BudgetWarningBanner(
                              warningCategories: warningCategories,
                              overCategories: overCategories,
                            ),

                            // 2. Summary Card
                            BudgetSummaryCard(
                              totalBudgetLimit: totalLimit,
                              totalSpent: totalSpent,
                            ),
                            const SizedBox(height: 24),

                            // 3. Overall Limit Quick Access Card (if any exists)
                            if (overallItem != null) ...[
                              Text(
                                'OVERALL LIMIT',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: theme.hintColor,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 8),
                              BudgetProgressCard(
                                item: overallItem,
                                onEdit: () => context.pushNamed(
                                  'editBudget',
                                  extra: overallItem.budget,
                                ),
                                onDelete: () =>
                                    vm.removeBudget(overallItem.budget.id),
                              ),
                              const SizedBox(height: 24),
                            ],

                            // 4. Quick Action or Navigation to list
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'CATEGORY BUDGETS',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: theme.hintColor,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.pushNamed('budgetList'),
                                  child: const Text('View All Categories'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Preview list of category progress (up to 3 items)
                            if (categoryBudgets.isEmpty)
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
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 32,
                                    horizontal: 16,
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.add_card_outlined,
                                        size: 44,
                                        color: theme.hintColor.withOpacity(0.5),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'No category budgets set',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Set specific budgets for Food, Shopping, etc.',
                                        style: TextStyle(
                                          color: theme.hintColor,
                                          fontSize: 12,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              ...categoryBudgets.take(3).map((item) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: BudgetProgressCard(
                                    item: item,
                                    onEdit: () => context.pushNamed(
                                      'editBudget',
                                      extra: item.budget,
                                    ),
                                    onDelete: () =>
                                        vm.removeBudget(item.budget.id),
                                  ),
                                );
                              }).toList(),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: emeraldGreen,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => context.pushNamed('addBudget'),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
