import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/analytics/domain/entities/expense_by_category.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';

class TopCategoryTile extends ConsumerWidget {
  final ExpenseByCategory item;
  final String? currencySymbol;

  const TopCategoryTile({Key? key, required this.item, this.currencySymbol})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = currencySymbol ?? ref.watch(currencySymbolProvider);
    final theme = Theme.of(context);

    Color themeColor = const Color(0xFF1390D8);
    try {
      final parsed = int.tryParse(item.categoryColor);
      if (parsed != null) {
        themeColor = Color(parsed);
      }
    } catch (_) {}

    // Icon resolution
    IconData iconData = Icons.help_outline;
    switch (item.categoryIcon) {
      case 'shopping_bag':
        iconData = Icons.shopping_bag;
        break;
      case 'restaurant':
        iconData = Icons.restaurant;
        break;
      case 'directions_car':
        iconData = Icons.directions_car;
        break;
      case 'home':
        iconData = Icons.home;
        break;
      case 'movie':
        iconData = Icons.movie;
        break;
      case 'school':
        iconData = Icons.school;
        break;
      case 'medical_services':
        iconData = Icons.medical_services;
        break;
      case 'work':
        iconData = Icons.work;
        break;
      case 'flight':
        iconData = Icons.flight;
        break;
      case 'laptop':
        iconData = Icons.laptop;
        break;
      case 'card_giftcard':
        iconData = Icons.card_giftcard;
        break;
      case 'sports_esports':
        iconData = Icons.sports_esports;
        break;
      default:
        iconData = Icons.help_outline;
    }

    final percentageStr = (item.percentage * 100).toStringAsFixed(0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(iconData, color: themeColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.categoryName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$percentageStr% of total spending',
                      style: TextStyle(fontSize: 11, color: theme.hintColor),
                    ),
                  ],
                ),
              ),
              Text(
                '$symbol${item.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: item.percentage,
              minHeight: 5,
              backgroundColor: theme.dividerColor.withOpacity(0.06),
              color: themeColor,
            ),
          ),
        ],
      ),
    );
  }
}
