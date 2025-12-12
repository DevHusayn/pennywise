import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class CategoryPieChart extends StatelessWidget {
  final Map<String, double> data;
  final String? title;

  const CategoryPieChart({super.key, required this.data, this.title});

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final total = entries.fold<double>(0.0, (s, e) => s + (e.value));

    if (entries.isEmpty || total == 0) {
      return const Center(child: Text('No data'));
    }

    return PieChart(
      PieChartData(
        sections: List.generate(entries.length, (i) {
          final e = entries[i];
          final value = e.value;
          final percent = total > 0 ? (value / total) * 100 : 0.0;
          return PieChartSectionData(
            value: value,
            title: '${e.key}\n${percent.toStringAsFixed(0)}% ',
            radius: 50,
            titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
            color: Colors.primaries[i % Colors.primaries.length],
          );
        }),
        sectionsSpace: 2,
        centerSpaceRadius: 20,
      ),
    );
  }
}
