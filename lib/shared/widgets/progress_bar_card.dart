import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';

class ProgressBarCard extends ConsumerWidget {
  final String title;
  final double limitAmount;
  final double spentAmount;
  final double progressPercent;
  final String? currencySymbol;

  const ProgressBarCard({
    Key? key,
    required this.title,
    required this.limitAmount,
    required this.spentAmount,
    required this.progressPercent,
    this.currencySymbol,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = currencySymbol ?? ref.watch(currencySymbolProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color progressColor;
    if (progressPercent < 0.8) {
      progressColor = const Color(0xFF0CA678);
    } else if (progressPercent < 1.0) {
      progressColor = const Color(0xFFF59F00);
    } else {
      progressColor = const Color(0xFFE03131);
    }

    final displayPercent = (progressPercent * 100).toStringAsFixed(0);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
      ),
      color: isDark ? Colors.grey[850] : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$displayPercent%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: progressColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progressPercent.clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                color: progressColor,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Spent: $symbol${spentAmount.toStringAsFixed(2)}',
                  style: TextStyle(color: theme.hintColor, fontSize: 13),
                ),
                Text(
                  'Budget: $symbol${limitAmount.toStringAsFixed(2)}',
                  style: TextStyle(color: theme.hintColor, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
