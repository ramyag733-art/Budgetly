import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/presentation/providers/goal_list_view_model.dart';
import 'package:budgetly/features/goals/presentation/widgets/goal_progress_card.dart';
import 'package:budgetly/features/goals/presentation/widgets/empty_goals_widget.dart';
import 'goal_details_bottom_sheet.dart';

class GoalListScreen extends ConsumerWidget {
  const GoalListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(goalListViewModelProvider);
    final vm = ref.read(goalListViewModelProvider.notifier);

    const skyBlue = Color(0xFF1390D8);

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'All Savings Goals',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator(color: skyBlue))
            : RefreshIndicator(
                onRefresh: () async => vm.clearError(),
                color: skyBlue,
                child: state.goals.isEmpty
                    ? EmptyGoalsWidget(
                        onAdd: () => context.pushNamed('addGoal'),
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        itemCount: state.goals.length,
                        itemBuilder: (ctx, index) {
                          final goal = state.goals[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: GoalProgressCard(
                              goal: goal,
                              onTap: () =>
                                  GoalDetailsBottomSheet.show(context, goal),
                              onEdit: () =>
                                  context.pushNamed('editGoal', extra: goal),
                              onDelete: () => vm.removeGoal(goal.id),
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
