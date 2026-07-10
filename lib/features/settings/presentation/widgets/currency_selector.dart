import 'package:flutter/material.dart';

class CurrencySelector extends StatelessWidget {
  final String selectedCurrency;
  final ValueChanged<String> onSelected;

  const CurrencySelector({
    Key? key,
    required this.selectedCurrency,
    required this.onSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencies = {
      'USD': 'USD (\$)',
      'INR': 'INR (₹)',
      'EUR': 'EUR (€)',
      'GBP': 'GBP (£)',
    };

    return AlertDialog(
      title: const Text(
        'Select Currency',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: currencies.entries.map((e) {
          final isSelected = selectedCurrency == e.key;
          return RadioListTile<String>(
            title: Text(e.value),
            value: e.key,
            groupValue: selectedCurrency,
            onChanged: (val) {
              if (val != null) {
                onSelected(val);
                Navigator.pop(context);
              }
            },
            activeColor: const Color(0xFF1390D8),
          );
        }).toList(),
      ),
    );
  }
}
