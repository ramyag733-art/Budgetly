import 'package:flutter/material.dart';

class EmptyAnalyticsWidget extends StatelessWidget {
  const EmptyAnalyticsWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 64,
              color: theme.hintColor.withOpacity(0.4),
            ),
            const SizedBox(height: 24),
            const Text(
              'No financial transactions found',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Try selecting a different date range or add new transactions to see your financial analytics, breakdowns, and trend charts.',
              style: TextStyle(
                fontSize: 13,
                color: theme.hintColor,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
