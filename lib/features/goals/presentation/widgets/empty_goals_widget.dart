import 'package:flutter/material.dart';

class EmptyGoalsWidget extends StatelessWidget {
  final VoidCallback? onAdd;

  const EmptyGoalsWidget({Key? key, this.onAdd}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.savings_outlined,
              size: 64,
              color: theme.hintColor.withOpacity(0.4),
            ),
            const SizedBox(height: 24),
            const Text(
              'No savings goals set',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a savings goal for a new computer, a vacation, or emergency funds to track your milestones.',
              style: TextStyle(
                fontSize: 13,
                color: theme.hintColor,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            if (onAdd != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add Goal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1390D8),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
