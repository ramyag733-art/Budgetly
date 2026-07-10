import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/app/router/router.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart'
    as domain;
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/presentation/providers/transactions_providers.dart';
import 'package:budgetly/features/transactions/presentation/providers/transaction_list_view_model.dart';
import 'package:budgetly/shared/widgets/amount_display.dart';

class TransactionDetailsBottomSheet extends ConsumerWidget {
  final Transaction transaction;

  const TransactionDetailsBottomSheet({Key? key, required this.transaction})
    : super(key: key);

  static void show(BuildContext context, Transaction transaction) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) =>
          TransactionDetailsBottomSheet(transaction: transaction),
    );
  }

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
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    final emeraldGreen = const Color(0xFF0CA678);

    final categoriesMap = categoriesAsync.maybeWhen(
      data: (list) => <String, domain.Category>{for (final c in list) c.id: c},
      orElse: () => <String, domain.Category>{},
    );

    final category = categoriesMap[transaction.categoryId];
    final iconName = category?.icon ?? 'more_horiz';
    final colorVal = category?.color ?? '0xFF9E9E9E';
    final iconColor = _getColor(colorVal);

    final formattedDate = DateFormat(
      'EEEE, MMMM dd, yyyy',
    ).format(transaction.transactionDate);
    final formattedTime = DateFormat('hh:mm a').format(transaction.createdAt);

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Category name & Icon
          Row(
            children: [
              CircleAvatar(
                backgroundColor: iconColor.withOpacity(0.1),
                radius: 24,
                child: Icon(_getIconData(iconName), color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category?.name ?? 'Other',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      transaction.type.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: transaction.type == 'income'
                            ? emeraldGreen
                            : Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ),
              // Big Amount
              AmountDisplay(
                amount: transaction.amount,
                type: transaction.type,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Divider(color: theme.dividerColor.withOpacity(0.08)),
          const SizedBox(height: 16),

          // Date & Time details
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: theme.hintColor,
              ),
              const SizedBox(width: 12),
              Text(
                '$formattedDate at $formattedTime',
                style: TextStyle(color: theme.hintColor, fontSize: 14),
              ),
            ],
          ),

          // Note if present
          if (transaction.notes != null && transaction.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.notes, size: 18, color: theme.hintColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    transaction.notes!,
                    style: TextStyle(color: theme.hintColor, fontSize: 14),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 32),

          // Action Buttons Edit / Delete
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.pop(); // Close sheet
                    context.pushNamed(
                      AppRoute.editTransaction,
                      extra: transaction,
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text(
                    'Edit',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: theme.dividerColor),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    context.pop(); // Close sheet

                    // Trigger Delete
                    await ref
                        .read(transactionListViewModelProvider.notifier)
                        .deleteTx(transaction.id);

                    // Show SnackBar with Undo
                    if (context.mounted) {
                      final snackBar = SnackBar(
                        content: const Text('Transaction deleted'),
                        action: SnackBarAction(
                          label: 'Undo',
                          textColor: emeraldGreen,
                          onPressed: () async {
                            final restored = transaction.copyWith(
                              isDeleted: false,
                              deletedAt: null,
                              pendingSync: true,
                            );
                            await ref.read(addTransactionProvider)(restored);
                          },
                        ),
                        behavior: SnackBarBehavior.floating,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                    }
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text(
                    'Delete',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE03131),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
