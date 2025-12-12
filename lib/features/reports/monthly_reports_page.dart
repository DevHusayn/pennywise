import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/transaction_model.dart';
import '../../utils/report_utils.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/category_pie_chart.dart';
import '../auth/auth_service.dart';

class MonthlyReportsPage extends ConsumerStatefulWidget {
  const MonthlyReportsPage({super.key});

  @override
  ConsumerState<MonthlyReportsPage> createState() => _MonthlyReportsPageState();
}

class _MonthlyReportsPageState extends ConsumerState<MonthlyReportsPage>
    with SingleTickerProviderStateMixin {
  late DateTime selectedDate;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Reports'), centerTitle: false),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<TransactionModel>(
          'transactions',
        ).listenable(),
        builder: (context, Box<TransactionModel> box, _) {
          final userId = ref.read(authServiceProvider).currentUser?.uid;
          final userTransactions = userId != null
              ? box.values.where((t) => t.userId == userId).toList()
              : <TransactionModel>[];
          final report = ReportUtils.generateMonthlyReport(
            userTransactions,
            selectedDate.month,
            selectedDate.year,
          );

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Month Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () {
                            setState(
                              () => selectedDate = DateTime(
                                selectedDate.year,
                                selectedDate.month - 1,
                              ),
                            );
                          },
                        ),
                        Text(
                          '${_monthName(selectedDate.month)} ${selectedDate.year}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward),
                          onPressed: _isCurrentMonth()
                              ? null
                              : () {
                                  setState(
                                    () => selectedDate = DateTime(
                                      selectedDate.year,
                                      selectedDate.month + 1,
                                    ),
                                  );
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Summary Cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildReportCard(
                            'Income',
                            CurrencyFormatter.formatWithSymbol(
                                report.totalIncome),
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildReportCard(
                            'Expense',
                            CurrencyFormatter.formatWithSymbol(
                                report.totalExpense),
                            Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildReportCard(
                      'Net Balance',
                      CurrencyFormatter.formatWithSymbol(report.netBalance),
                      report.netBalance >= 0 ? Colors.blue : Colors.orange,
                    ),
                    const SizedBox(height: 20),

                    // Category Breakdown
                    const Text(
                      'Spending by Category',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    if (report.categoryBreakdown.isNotEmpty)
                      SizedBox(
                        height: 250,
                        child: CategoryPieChart(data: report.categoryBreakdown),
                      )
                    else
                      const Text('No transactions this month'),
                    const SizedBox(height: 20),

                    // Detailed Breakdown
                    const Text(
                      'Category Details',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    ...report.categoryBreakdown.entries.map(
                      (entry) => Card(
                        child: ListTile(
                          title: Text(entry.key),
                          trailing: Text(
                            CurrencyFormatter.formatWithSymbol(entry.value),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Summary Stats
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Summary',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildSummaryRow(
                              'Total Transactions',
                              report.transactionCount.toString(),
                            ),
                            _buildSummaryRow(
                              'Average Transaction',
                              CurrencyFormatter.formatWithSymbol(
                                  report.transactionCount > 0
                                      ? report.totalExpense /
                                          report.transactionCount
                                      : 0),
                            ),
                            _buildSummaryRow(
                              'Savings Rate',
                              '${(report.totalIncome > 0 ? (report.netBalance / report.totalIncome * 100) : 0).toStringAsFixed(1)}%',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportCard(String label, String amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            amount,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  bool _isCurrentMonth() {
    final now = DateTime.now();
    return selectedDate.year == now.year && selectedDate.month == now.month;
  }
}
