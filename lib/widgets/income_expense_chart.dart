import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class IncomeExpenseChart extends StatelessWidget {
  final double income;
  final double expense;

  const IncomeExpenseChart({
    super.key,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [BarChartRodData(toY: income, color: Colors.green)],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [BarChartRodData(toY: expense, color: Colors.red)],
          ),
        ],
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() == 0) return const Text('Income');
                if (value.toInt() == 1) return const Text('Expense');
                return const Text('');
              },
            ),
          ),
        ),
      ),
    );
  }
}
