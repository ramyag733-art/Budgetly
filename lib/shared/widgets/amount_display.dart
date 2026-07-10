import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';

class AmountDisplay extends ConsumerWidget {
  final double amount;
  final String type; // 'income' | 'expense' | 'balance'
  final TextStyle? style;
  final String? currencySymbol;

  const AmountDisplay({
    Key? key,
    required this.amount,
    required this.type,
    this.style,
    this.currencySymbol,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbol = currencySymbol ?? ref.watch(currencySymbolProvider);
    final formatter = NumberFormat.simpleCurrency(name: '', decimalDigits: 2);
    final formattedAmount = formatter.format(amount.abs());
    final displayString = amount < 0 || type == 'expense'
        ? '-$symbol$formattedAmount'
        : (type == 'income'
              ? '+$symbol$formattedAmount'
              : '$symbol$formattedAmount');

    Color displayColor;
    if (type == 'income') {
      displayColor = const Color(0xFF0CA678); // emeraldGreen
    } else if (type == 'expense') {
      displayColor = Colors.redAccent;
    } else {
      displayColor = amount >= 0 ? const Color(0xFF0CA678) : Colors.redAccent;
    }

    return Text(
      displayString,
      style:
          (style ?? const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))
              .copyWith(color: displayColor),
    );
  }
}
