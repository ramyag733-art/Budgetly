import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/budgets/presentation/providers/budget_list_view_model.dart';
import 'package:budgetly/features/budgets/presentation/widgets/budget_progress_card.dart';
import 'budget_details_bottom_sheet.dart';

class BudgetListScreen extends ConsumerWidget {
  const BudgetListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(budgetListViewModelProvider);
    final vm = ref.read(budgetListViewModelProvider.notifier);

    const emeraldGreen = Color(0xFF0CA678);

    // List of active budgets (filtering out overall budget since this is the itemized category list screen)
    final categoryBudgets = state.budgetItems
        .where((item) => item.budget.categoryId != null)
        .toList();

    final dateStr = DateFormat(
      'MMMM yyyy',
    ).format(DateTime(state.selectedYear, state.selectedMonth));

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Category Budgets',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Month Switcher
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
                      onRefresh: () async => vm.clearError(),
                      color: emeraldGreen,
                      child: categoryBudgets.isEmpty
                          ? ListView(
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.4,
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_card_outlined,
                                          size: 48,
                                          color: theme.hintColor.withOpacity(
                                            0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        const Text(
                                          'No category budgets configured',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Add limits on categories to start tracking limits.',
                                          style: TextStyle(
                                            color: theme.hintColor,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(20.0),
                              itemCount: categoryBudgets.length,
                              itemBuilder: (context, index) {
                                final item = categoryBudgets[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: BudgetProgressCard(
                                    item: item,
                                    onTap: () => BudgetDetailsBottomSheet.show(
                                      context,
                                      item,
                                      state.selectedMonth,
                                      state.selectedYear,
                                    ),
                                    onEdit: () => context.pushNamed(
                                      'editBudget',
                                      extra: item.budget,
                                    ),
                                    onDelete: () =>
                                        vm.removeBudget(item.budget.id),
                                  ),
                                );
                              },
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
