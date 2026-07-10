import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/presentation/providers/goal_contribution_view_model.dart';
import 'package:budgetly/features/goals/presentation/providers/goals_providers.dart';
import 'package:budgetly/features/goals/presentation/widgets/goal_status_badge.dart';
import 'package:budgetly/features/goals/presentation/widgets/goal_contribution_tile.dart';

class GoalDetailsBottomSheet extends ConsumerWidget {
  final Goal goal;

  const GoalDetailsBottomSheet({Key? key, required this.goal})
    : super(key: key);

  static void show(BuildContext context, Goal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => GoalDetailsBottomSheet(goal: goal),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch progress and contribution stream reactively
    final progressAsync = ref.watch(goalProgressProvider(goal.id));
    final contributionsAsync = ref.watch(goalContributionsProvider(goal.id));

    final double savedAmount = progressAsync.maybeWhen(
      data: (val) => val,
      orElse: () => 0.0,
    );

    final target = goal.targetAmount;
    final remaining = target - savedAmount;
    final percent = target > 0 ? (savedAmount / target) : 0.0;
    final percentStr = (percent * 100).toStringAsFixed(0);

    Color themeColor = const Color(0xFF1390D8);
    try {
      final parsed = int.tryParse(goal.colorKey);
      if (parsed != null) {
        themeColor = Color(parsed);
      }
    } catch (_) {}

    final dateStr = goal.targetDate != null
        ? DateFormat('MMM dd, yyyy').format(goal.targetDate!)
        : 'No target date';

    final cvm = ref.read(goalContributionViewModelProvider(goal.id).notifier);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (ctx, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            children: [
              // Handlebar
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // Title block
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Target Date: $dateStr',
                            style: TextStyle(
                              fontSize: 13,
                              color: theme.hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GoalStatusBadge(status: goal.status),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Stats summary
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: themeColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: themeColor.withOpacity(0.12)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saved',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.hintColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '\$${savedAmount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: themeColor,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Target Limit',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.hintColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '\$${target.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: percent.clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: isDark
                              ? Colors.grey[800]
                              : Colors.grey[100],
                          color: themeColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$percentStr% Achieved',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: themeColor,
                            ),
                          ),
                          Text(
                            remaining <= 0
                                ? 'Target Reached! 🎉'
                                : '\$${remaining.toStringAsFixed(2)} needed',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: remaining <= 0
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: remaining <= 0
                                  ? const Color(0xFF0CA678)
                                  : theme.hintColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Add Contribution Shortcut
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.pushNamed('addGoalContribution', extra: goal.id);
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Add Contribution Deposit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Timeline header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'CONTRIBUTION TIMELINE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: theme.hintColor,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Contributions Timeline List
              Expanded(
                child: contributionsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error: $err')),
                  data: (list) {
                    if (list.isEmpty) {
                      return Center(
                        child: Text(
                          'No contributions logged yet',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.hintColor,
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      itemCount: list.length,
                      itemBuilder: (ctx, idx) {
                        final c = list[idx];
                        return GoalContributionTile(
                          contribution: c,
                          onDelete: () => cvm.removeContribution(c.id),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
