import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/shared/widgets/amount_display.dart';

class TransactionRow extends StatelessWidget {
  final Transaction transaction;
  final Category? category;
  final String? currencySymbol;

  const TransactionRow({
    Key? key,
    required this.transaction,
    this.category,
    this.currencySymbol,
  }) : super(key: key);

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'work':
        return Icons.work;
      case 'laptop':
        return Icons.laptop;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'monetization_on':
        return Icons.monetization_on;
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'receipt':
        return Icons.receipt;
      case 'movie':
        return Icons.movie;
      case 'medical_services':
        return Icons.medical_services;
      case 'school':
        return Icons.school;
      default:
        return Icons.more_horiz;
    }
  }

  Color _getColor(String colorString) {
    try {
      return Color(int.parse(colorString));
    } catch (_) {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconName = category?.icon ?? 'more_horiz';
    final colorVal = category?.color ?? '0xFF9E9E9E';
    final iconColor = _getColor(colorVal);
    final formattedDate = DateFormat(
      'MMM dd, yyyy',
    ).format(transaction.transactionDate);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: iconColor.withOpacity(0.1),
            child: Icon(_getIconData(iconName), color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.notes?.isNotEmpty == true
                      ? transaction.notes!
                      : (category?.name ?? 'Other'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  formattedDate,
                  style: TextStyle(fontSize: 12, color: theme.hintColor),
                ),
              ],
            ),
          ),
          AmountDisplay(
            amount: transaction.amount,
            type: transaction.type,
            currencySymbol: currencySymbol,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
