import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/app/router/router.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/presentation/providers/goal_list_view_model.dart';
import 'package:budgetly/features/goals/presentation/providers/goals_providers.dart';
import 'package:budgetly/features/goals/presentation/widgets/goal_summary_card.dart';
import 'package:budgetly/features/goals/presentation/widgets/goal_progress_card.dart';
import 'package:budgetly/features/goals/presentation/widgets/goal_completion_banner.dart';
import 'package:budgetly/features/goals/presentation/widgets/empty_goals_widget.dart';
import 'goal_details_bottom_sheet.dart';

class GoalOverviewScreen extends ConsumerWidget {
  const GoalOverviewScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(goalListViewModelProvider);
    final vm = ref.read(goalListViewModelProvider.notifier);

    const emeraldGreen = Color(0xFF0CA678);
    const skyBlue = Color(0xFF1390D8);

    // Sum limits and progress values reactively
    final activeGoals = state.goals;

    // We can resolve total target and total saved by reading the progress of each goal
    double totalTarget = 0.0;
    double totalSaved = 0.0;
    bool hasAnyCompleted = false;

    for (final goal in activeGoals) {
      totalTarget += goal.targetAmount;
      final savedAsync = ref.watch(goalProgressProvider(goal.id));
      final saved = savedAsync.maybeWhen(data: (val) => val, orElse: () => 0.0);
      totalSaved += saved;
      if (saved >= goal.targetAmount) {
        hasAnyCompleted = true;
      }
    }

    // Show undo-delete SnackBar
    ref.listen<Goal?>(goalListViewModelProvider.select((s) => s.lastDeleted), (
      prev,
      lastDeleted,
    ) {
      if (lastDeleted != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Goal deleted'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'UNDO',
              textColor: skyBlue,
              onPressed: () => vm.undoDelete(),
            ),
          ),
        );
      }
    });

    // Show error SnackBar
    ref.listen<String?>(
      goalListViewModelProvider.select((s) => s.errorMessage),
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
        title: const Text(
          'Savings Goals',
          style: TextStyle(fontWeight: FontWeight.bold),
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
                  selected: const {1},
                  onSelectionChanged: (set) {
                    if (set.first == 0) {
                      context.goNamed(AppRoute.budgets);
                    }
                  },
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: skyBlue.withOpacity(0.16),
                    selectedForegroundColor: skyBlue,
                  ),
                ),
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
                      child: activeGoals.isEmpty
                          ? EmptyGoalsWidget(
                              onAdd: () => context.pushNamed('addGoal'),
                            )
                          : SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Celebration Banner
                                  GoalCompletionBanner(
                                    isCompleted: hasAnyCompleted,
                                  ),

                                  // Summary Card
                                  GoalSummaryCard(
                                    totalTarget: totalTarget,
                                    totalSaved: totalSaved,
                                  ),
                                  const SizedBox(height: 24),

                                  // Category list section
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'ACTIVE SAVINGS GOALS',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: theme.hintColor,
                                          letterSpacing: 1.1,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            context.pushNamed('goalList'),
                                        child: const Text('View All Goals'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  ...activeGoals.take(3).map((goal) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: GoalProgressCard(
                                        goal: goal,
                                        onTap: () =>
                                            GoalDetailsBottomSheet.show(
                                              context,
                                              goal,
                                            ),
                                        onEdit: () => context.pushNamed(
                                          'editGoal',
                                          extra: goal,
                                        ),
                                        onDelete: () => vm.removeGoal(goal.id),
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
        backgroundColor: skyBlue,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () => context.pushNamed('addGoal'),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
