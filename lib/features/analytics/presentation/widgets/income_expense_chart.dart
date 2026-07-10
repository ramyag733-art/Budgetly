import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/analytics/domain/entities/income_expense_trend.dart';

class IncomeExpenseChart extends StatelessWidget {
  final List<IncomeExpenseTrend> data;

  const IncomeExpenseChart({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (data.isEmpty) {
      return Container(
        height: 220,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'No trend data to display',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    const incomeColor = Color(0xFF0CA678); // Emerald Green
    const expenseColor = Color(0xFFFD7E14); // Orange

    // Build fl_chart line spots
    final incomeSpots = <FlSpot>[];
    final expenseSpots = <FlSpot>[];

    double maxVal = 100.0;

    for (int i = 0; i < data.length; i++) {
      final point = data[i];
      final x = i.toDouble();
      incomeSpots.add(FlSpot(x, point.income));
      expenseSpots.add(FlSpot(x, point.expense));

      if (point.income > maxVal) maxVal = point.income;
      if (point.expense > maxVal) maxVal = point.expense;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _legendItem('Income', incomeColor),
            const SizedBox(width: 24),
            _legendItem('Expense', expenseColor),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.dividerColor.withOpacity(0.08),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 42,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value >= 1000
                            ? '\$${(value / 1000).toStringAsFixed(1)}k'
                            : '\$${value.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 10, color: theme.hintColor),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 24,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= data.length) {
                        return const SizedBox.shrink();
                      }
                      // Show labels selectively to avoid overlapping
                      final date = data[idx].date;
                      final label = DateFormat('MM/dd').format(date);

                      // Only show every few labels if there are many data points
                      if (data.length > 7 && idx % (data.length ~/ 4) != 0) {
                        return const SizedBox.shrink();
                      }

                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          label,
                          style: TextStyle(fontSize: 9, color: theme.hintColor),
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border(
                  bottom: BorderSide(
                    color: theme.dividerColor.withOpacity(0.12),
                  ),
                  left: BorderSide(color: theme.dividerColor.withOpacity(0.12)),
                ),
              ),
              minX: 0,
              maxX: (data.length - 1).toDouble(),
              minY: 0,
              maxY: maxVal * 1.15, // give some padding on top
              lineBarsData: [
                LineChartBarData(
                  spots: incomeSpots,
                  isCurved: true,
                  color: incomeColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: incomeColor.withOpacity(0.06),
                  ),
                ),
                LineChartBarData(
                  spots: expenseSpots,
                  isCurved: true,
                  color: expenseColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: expenseColor.withOpacity(0.06),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
