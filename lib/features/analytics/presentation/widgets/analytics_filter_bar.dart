import 'package:flutter/material.dart';
import 'package:budgetly/features/analytics/presentation/providers/analytics_state.dart';

class AnalyticsFilterBar extends StatelessWidget {
  final AnalyticsPeriodFilter selectedFilter;
  final Function(AnalyticsPeriodFilter) onSelected;
  final VoidCallback? onCustomDatePicked;

  const AnalyticsFilterBar({
    Key? key,
    required this.selectedFilter,
    required this.onSelected,
    this.onCustomDatePicked,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const skyBlue = Color(0xFF1390D8);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: AnalyticsPeriodFilter.values.map((filter) {
          final isSelected = selectedFilter == filter;
          String label = '';

          switch (filter) {
            case AnalyticsPeriodFilter.today:
              label = 'Today';
              break;
            case AnalyticsPeriodFilter.thisWeek:
              label = 'This Week';
              break;
            case AnalyticsPeriodFilter.thisMonth:
              label = 'This Month';
              break;
            case AnalyticsPeriodFilter.lastMonth:
              label = 'Last Month';
              break;
            case AnalyticsPeriodFilter.last3Months:
              label = '3 Months';
              break;
            case AnalyticsPeriodFilter.last6Months:
              label = '6 Months';
              break;
            case AnalyticsPeriodFilter.thisYear:
              label = 'This Year';
              break;
            case AnalyticsPeriodFilter.custom:
              label = 'Custom Range';
              break;
          }

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (val) {
                if (filter == AnalyticsPeriodFilter.custom) {
                  onCustomDatePicked?.call();
                } else {
                  onSelected(filter);
                }
              },
              selectedColor: skyBlue.withOpacity(0.14),
              disabledColor: Colors.transparent,
              checkmarkColor: skyBlue,
              labelStyle: TextStyle(
                color: isSelected ? skyBlue : theme.textTheme.bodyMedium?.color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? skyBlue
                      : theme.dividerColor.withOpacity(0.4),
                  width: 1,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
