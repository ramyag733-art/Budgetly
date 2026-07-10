import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/analytics/presentation/providers/analytics_state.dart';
import 'package:budgetly/features/analytics/presentation/providers/analytics_view_model.dart';
import 'package:budgetly/features/analytics/presentation/widgets/summary_metric_card.dart';
import 'package:budgetly/features/analytics/presentation/widgets/category_pie_chart.dart';
import 'package:budgetly/features/analytics/presentation/widgets/income_expense_chart.dart';
import 'package:budgetly/features/analytics/presentation/widgets/cash_flow_chart.dart';
import 'package:budgetly/features/analytics/presentation/widgets/analytics_filter_bar.dart';
import 'package:budgetly/features/analytics/presentation/widgets/top_category_tile.dart';
import 'package:budgetly/features/analytics/presentation/widgets/empty_analytics_widget.dart';

class AnalyticsOverviewScreen extends ConsumerWidget {
  const AnalyticsOverviewScreen({Key? key}) : super(key: key);

  Future<void> _pickCustomRange(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 3650)),
      lastDate: now.add(const Duration(days: 365)),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: const Color(0xFF1390D8)),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange != null) {
      ref
          .read(analyticsViewModelProvider.notifier)
          .updateFilter(
            AnalyticsPeriodFilter.custom,
            start: pickedRange.start,
            end: pickedRange.end,
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final state = ref.watch(analyticsViewModelProvider);
    final vm = ref.read(analyticsViewModelProvider.notifier);

    const emeraldGreen = Color(0xFF0CA678);
    const coralRed = Color(0xFFF03E3E);
    const orangeTheme = Color(0xFFFD7E14);
    const skyBlue = Color(0xFF1390D8);

    final summary = state.summary;
    final totalIncome = summary?.totalIncome ?? 0.0;
    final totalExpense = summary?.totalExpense ?? 0.0;
    final savings = summary?.savings ?? 0.0;
    final netBalance = summary?.netBalance ?? 0.0;

    final showEmpty =
        summary == null ||
        (totalIncome == 0.0 &&
            totalExpense == 0.0 &&
            state.expenseByCategory.isEmpty);

    final startStr = DateFormat('MMM dd, yyyy').format(state.startDate);
    final endStr = DateFormat('MMM dd, yyyy').format(state.endDate);

    // Listen to errors
    ref.listen<String?>(
      analyticsViewModelProvider.select((s) => s.errorMessage),
      (prev, err) {
        if (err != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(err),
              behavior: SnackBarBehavior.floating,
              backgroundColor: coralRed,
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
          AppLocalizations.of(context)?.analyticsTitle ?? 'Analytics',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Period Filter pill row
            Container(
              color: isDark ? Colors.grey[900] : Colors.white,
              child: Column(
                children: [
                  AnalyticsFilterBar(
                    selectedFilter: state.selectedFilter,
                    onSelected: vm.updateFilter,
                    onCustomDatePicked: () => _pickCustomRange(context, ref),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0, top: 4),
                    child: Text(
                      '$startStr — $endStr',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: theme.hintColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: state.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: skyBlue),
                    )
                  : RefreshIndicator(
                      onRefresh: () async => vm.clearError(),
                      color: skyBlue,
                      child: showEmpty
                          ? const SingleChildScrollView(
                              physics: AlwaysScrollableScrollPhysics(),
                              child: Padding(
                                padding: EdgeInsets.only(top: 80.0),
                                child: EmptyAnalyticsWidget(),
                              ),
                            )
                          : SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: 16.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Grid metrics
                                  GridView.count(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    crossAxisCount: 2,
                                    childAspectRatio: 1.7,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    children: [
                                      SummaryMetricCard(
                                        title: 'Total Inflow',
                                        amount: totalIncome,
                                        icon: Icons.trending_up,
                                        color: emeraldGreen,
                                      ),
                                      SummaryMetricCard(
                                        title: 'Total Outflow',
                                        amount: totalExpense,
                                        icon: Icons.trending_down,
                                        color: coralRed,
                                      ),
                                      SummaryMetricCard(
                                        title: 'Net Savings',
                                        amount: savings,
                                        icon: Icons.savings_outlined,
                                        color: orangeTheme,
                                      ),
                                      SummaryMetricCard(
                                        title: 'Balance',
                                        amount: netBalance,
                                        icon: Icons
                                            .account_balance_wallet_outlined,
                                        color: skyBlue,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),

                                  // Card containing Cash Flow grouped bar chart
                                  _sectionHeader('Monthly Cash Flow'),
                                  const SizedBox(height: 10),
                                  _chartContainer(
                                    context,
                                    CashFlowChart(data: state.monthlyTrend),
                                  ),
                                  const SizedBox(height: 24),

                                  // Card containing Pie chart distribution
                                  _sectionHeader('Expenses by Category'),
                                  const SizedBox(height: 10),
                                  _chartContainer(
                                    context,
                                    CategoryPieChart(
                                      data: state.expenseByCategory,
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Card containing Timeline Line chart
                                  _sectionHeader('Income & Expense Trend'),
                                  const SizedBox(height: 10),
                                  _chartContainer(
                                    context,
                                    IncomeExpenseChart(
                                      data: state.cashFlow?.trend ?? const [],
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Top Spending list view
                                  _sectionHeader('Top Spending Categories'),
                                  const SizedBox(height: 10),
                                  Card(
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      side: BorderSide(
                                        color: theme.dividerColor.withOpacity(
                                          0.12,
                                        ),
                                      ),
                                    ),
                                    color: isDark
                                        ? Colors.grey[850]
                                        : Colors.white,
                                    child: Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Column(
                                        children:
                                            state.expenseByCategory.isEmpty
                                            ? [
                                                const Center(
                                                  child: Text(
                                                    'No expense distributions found',
                                                    style: TextStyle(
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ),
                                              ]
                                            : state.expenseByCategory
                                                  .map(
                                                    (item) => TopCategoryTile(
                                                      item: item,
                                                    ),
                                                  )
                                                  .toList(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.1,
        color: Colors.grey,
      ),
    );
  }

  Widget _chartContainer(BuildContext context, Widget chartWidget) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.12)),
      ),
      color: isDark ? Colors.grey[850] : Colors.white,
      child: Padding(padding: const EdgeInsets.all(20.0), child: chartWidget),
    );
  }
}
