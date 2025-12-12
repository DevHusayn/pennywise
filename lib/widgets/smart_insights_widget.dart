import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pennywise/utils/report_utils.dart';
import 'package:pennywise/utils/currency_formatter.dart';
import '../app/providers.dart';

class SmartInsightsWidget extends ConsumerWidget {
  const SmartInsightsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use provider data which is already filtered by userId
    final transactions = ref.watch(transactionsProvider);
    final insights = ReportUtils.getFinancialInsights(transactions);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
            Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: transactions.isEmpty
          ? const Text('No insights available yet')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '💡 Smart Insights',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildInsightRow(
                  'Top Spending Category',
                  insights['topCategory'] ?? 'N/A',
                ),
                _buildInsightRow(
                  'Avg Monthly Expense',
                  CurrencyFormatter.formatWithSymbol(
                      (insights['averageMonthlyExpense'] as double?) ?? 0.0),
                ),
                _buildInsightRow(
                  'Savings Rate',
                  '${((insights['savingsRate'] as double?) ?? 0.0).toStringAsFixed(1)}%',
                ),
                _buildInsightRow(
                  'Total Income',
                  CurrencyFormatter.formatWithSymbol(
                      (insights['totalIncome'] as double?) ?? 0.0),
                ),
                _buildInsightRow(
                  'Total Expense',
                  CurrencyFormatter.formatWithSymbol(
                      (insights['totalExpense'] as double?) ?? 0.0),
                ),
                if (((insights['monthCount'] as int?) ?? 0) > 0)
                  _buildInsightRow(
                    'Data from',
                    '${insights['monthCount']} month(s)',
                  ),
              ],
            ),
    );
  }

  Widget _buildInsightRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(
            value.toString(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
