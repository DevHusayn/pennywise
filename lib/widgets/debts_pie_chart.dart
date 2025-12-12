import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pennywise/utils/currency_formatter.dart';

class DebtsPieChart extends StatelessWidget {
  final double owedToMe;
  final double iOwe;

  const DebtsPieChart({super.key, required this.owedToMe, required this.iOwe});

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: owedToMe,
            title:
                "Owed to Me\n${CurrencyFormatter.formatWithSymbol(owedToMe, showDecimals: false)}",
            color: Colors.blue,
            radius: 60,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            value: iOwe,
            title:
                "I Owe\n${CurrencyFormatter.formatWithSymbol(iOwe, showDecimals: false)}",
            color: Colors.orange,
            radius: 60,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
