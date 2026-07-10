import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/goals/domain/entities/goal_contribution.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';

class GoalContributionTile extends ConsumerWidget {
  final GoalContribution contribution;
  final VoidCallback? onDelete;
  final String? currencySymbol;

  const GoalContributionTile({
    Key? key,
    required this.contribution,
    this.onDelete,
    this.currencySymbol,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = currencySymbol ?? ref.watch(currencySymbolProvider);
    final theme = Theme.of(context);
    final dateStr = DateFormat('MMM dd, yyyy').format(contribution.date);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF1390D8).withOpacity(0.1),
            child: const Icon(
              Icons.trending_up,
              color: Color(0xFF1390D8),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contribution.note?.isNotEmpty == true
                      ? contribution.note!
                      : 'Savings Deposit',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  dateStr,
                  style: TextStyle(fontSize: 12, color: theme.hintColor),
                ),
              ],
            ),
          ),
          Text(
            '+$symbol${contribution.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0CA678), // Emerald Green
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 20,
              ),
              onPressed: onDelete,
            ),
          ],
        ],
      ),
    );
  }
}
