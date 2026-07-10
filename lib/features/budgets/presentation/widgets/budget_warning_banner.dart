import 'package:flutter/material.dart';

class BudgetWarningBanner extends StatelessWidget {
  final List<String> warningCategories;
  final List<String> overCategories;

  const BudgetWarningBanner({
    Key? key,
    required this.warningCategories,
    required this.overCategories,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (warningCategories.isEmpty && overCategories.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final hasOver = overCategories.isNotEmpty;
    final color = hasOver ? const Color(0xFFE03131) : const Color(0xFFF59F00);
    final icon = hasOver ? Icons.error_outline : Icons.warning_amber_outlined;

    String message = '';
    if (hasOver) {
      message = 'Exceeded budget in: ${overCategories.join(", ")}';
    } else {
      message =
          'Approaching budget limit (≥80%) in: ${warningCategories.join(", ")}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasOver ? 'Budget Exceeded' : 'Budget Warning',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey[300] : Colors.grey[800],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
