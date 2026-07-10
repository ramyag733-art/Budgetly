import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';

class GoalSummaryCard extends ConsumerWidget {
  final double totalTarget;
  final double totalSaved;
  final String? currencySymbol;

  const GoalSummaryCard({
    Key? key,
    required this.totalTarget,
    required this.totalSaved,
    this.currencySymbol,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = currencySymbol ?? ref.watch(currencySymbolProvider);
    final theme = Theme.of(context);
    final remaining = totalTarget - totalSaved;
    final percent = totalTarget > 0 ? (totalSaved / totalTarget) : 0.0;
    final percentStr = (percent * 100).toStringAsFixed(0);

    const skyBlue = Color(0xFF1390D8);

    return Card(
      elevation: 0,
      color: theme.colorScheme.secondaryContainer.withOpacity(0.25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: theme.colorScheme.secondary.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Goal Savings',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSecondaryContainer
                            .withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$symbol${totalSaved.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: skyBlue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$percentStr% Saved',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: skyBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Target',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSecondaryContainer
                              .withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$symbol${totalTarget.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: theme.colorScheme.onSecondaryContainer.withOpacity(
                    0.15,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        remaining <= 0 ? 'Surplus' : 'Remaining Needed',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSecondaryContainer
                              .withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$symbol${remaining.abs().toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: remaining <= 0
                              ? const Color(0xFF0CA678)
                              : theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percent.clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: theme.colorScheme.onSecondaryContainer
                    .withOpacity(0.08),
                color: skyBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
