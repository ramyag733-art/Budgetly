import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';
import 'package:budgetly/features/budgets/domain/usecases/watch_budgets_with_progress.dart';

class BudgetProgressCard extends ConsumerWidget {
  final BudgetProgressItem item;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final String? currencySymbol;

  const BudgetProgressCard({
    Key? key,
    required this.item,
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

    final name = item.categoryName ?? 'Overall';
    final amount = item.budget.amount;
    final spent = item.spentAmount;
    final percent = item.progressPercent;

    Color progressColor;
    if (percent < 0.8) {
      progressColor = const Color(0xFF0CA678); // Emerald Green
    } else if (percent < 1.0) {
      progressColor = const Color(0xFFF59F00); // Amber
    } else {
      progressColor = const Color(0xFFE03131); // Red
    }

    // Category icon key conversion or parsing
    IconData iconData = Icons.savings_outlined;
    if (item.categoryIcon != null) {
      switch (item.categoryIcon) {
        case 'restaurant':
          iconData = Icons.restaurant;
          break;
        case 'directions_car':
          iconData = Icons.directions_car;
          break;
        case 'shopping_bag':
          iconData = Icons.shopping_bag;
          break;
        case 'receipt_long':
          iconData = Icons.receipt_long;
          break;
        case 'movie':
          iconData = Icons.movie;
          break;
        case 'medical_services':
          iconData = Icons.medical_services;
          break;
        case 'school':
          iconData = Icons.school;
          break;
        case 'work':
          iconData = Icons.work;
          break;
        case 'local_giftcard':
          iconData = Icons.card_giftcard;
          break;
        default:
          iconData = Icons.category_outlined;
      }
    }

    Color iconBgColor = Colors.grey[400]!;
    if (item.categoryColor != null) {
      try {
        final parsedColor = int.tryParse(item.categoryColor!);
        if (parsedColor != null) {
          iconBgColor = Color(parsedColor);
        }
      } catch (_) {}
    } else if (item.budget.categoryId == null) {
      iconBgColor = const Color(0xFF0CA678); // Overall
    }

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
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: iconBgColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(iconData, color: iconBgColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (item.budget.categoryId == null)
                          Text(
                            'Overall monthly spending limit',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.hintColor,
                            ),
                          )
                        else
                          Text(
                            'Category Budget',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.hintColor,
                            ),
                          ),
                      ],
                    ),
                  ),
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
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: percent.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: isDark ? Colors.grey[800] : Colors.grey[100],
                  color: progressColor,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 13, color: theme.hintColor),
                      children: [
                        const TextSpan(text: 'Spent: '),
                        TextSpan(
                          text: '$symbol${spent.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 13, color: theme.hintColor),
                      children: [
                        const TextSpan(text: 'Limit: '),
                        TextSpan(
                          text: '$symbol${amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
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
