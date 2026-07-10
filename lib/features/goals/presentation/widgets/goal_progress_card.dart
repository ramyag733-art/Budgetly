import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/presentation/providers/goals_providers.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';
import 'goal_status_badge.dart';

class GoalProgressCard extends ConsumerWidget {
  final Goal goal;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final String? currencySymbol;

  const GoalProgressCard({
    Key? key,
    required this.goal,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.currencySymbol,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = currencySymbol ?? ref.watch(currencySymbolProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch total contributions reactively
    final progressAsync = ref.watch(goalProgressProvider(goal.id));
    final double savedAmount = progressAsync.maybeWhen(
      data: (val) => val,
      orElse: () => 0.0,
    );

    final target = goal.targetAmount;
    final remaining = target - savedAmount;
    final percent = target > 0 ? (savedAmount / target) : 0.0;
    final percentStr = (percent * 100).toStringAsFixed(0);

    Color themeColor = const Color(0xFF1390D8); // default skyBlue
    try {
      final parsedColor = int.tryParse(goal.colorKey);
      if (parsedColor != null) {
        themeColor = Color(parsedColor);
      }
    } catch (_) {}

    // Icon resolution
    IconData iconData = Icons.savings_outlined;
    switch (goal.iconKey) {
      case 'laptop':
        iconData = Icons.laptop;
        break;
      case 'directions_car':
        iconData = Icons.directions_car;
        break;
      case 'flight':
        iconData = Icons.flight;
        break;
      case 'home':
        iconData = Icons.home;
        break;
      case 'school':
        iconData = Icons.school;
        break;
      case 'card_giftcard':
        iconData = Icons.card_giftcard;
        break;
      case 'sports_esports':
        iconData = Icons.sports_esports;
        break;
      default:
        iconData = Icons.savings_outlined;
    }

    final dateStr = goal.targetDate != null
        ? DateFormat('MMM dd, yyyy').format(goal.targetDate!)
        : 'No target date';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.12)),
      ),
      color: isDark ? Colors.grey[850] : Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: themeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(iconData, color: themeColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Target Date: $dateStr',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Badges
                  Row(
                    children: [
                      GoalStatusBadge(status: goal.status),
                      if (onEdit != null || onDelete != null)
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (val) {
                            if (val == 'edit') {
                              onEdit?.call();
                            } else if (val == 'delete') {
                              onDelete?.call();
                            }
                          },
                          itemBuilder: (ctx) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: ListTile(
                                leading: Icon(Icons.edit_outlined, size: 18),
                                title: Text('Edit'),
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: ListTile(
                                leading: Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                  size: 18,
                                ),
                                title: Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.red),
                                ),
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Progress indicator & percent label
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$percentStr% Saved',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: themeColor,
                    ),
                  ),
                  Text(
                    '$symbol${savedAmount.toStringAsFixed(0)} / $symbol${target.toStringAsFixed(0)}',
                    style: TextStyle(fontSize: 13, color: theme.hintColor),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percent.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: isDark ? Colors.grey[800] : Colors.grey[100],
                  color: themeColor,
                ),
              ),
              const SizedBox(height: 10),

              // Remaining info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    remaining <= 0
                        ? 'Goal Achieved! 🎉'
                        : '$symbol${remaining.toStringAsFixed(2)} remaining',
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
    );
  }
}
