import 'package:flutter/material.dart';

/// Placeholder screen shown while the Budgets feature is under construction.
class BudgetsPlaceholderScreen extends StatelessWidget {
  const BudgetsPlaceholderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const emeraldGreen = Color(0xFF0CA678);

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Budgets & Goals',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: emeraldGreen.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.savings_outlined,
                size: 48,
                color: emeraldGreen,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Budgets & Goals',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Coming in Phase 1.6 — Set monthly budgets\nper category and track savings goals.',
              style: TextStyle(
                fontSize: 14,
                color: theme.hintColor,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
