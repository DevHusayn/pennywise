import 'package:pennywise/data/models/transaction_model.dart';

class MonthlyReport {
  final int month;
  final int year;
  final double totalIncome;
  final double totalExpense;
  final double netBalance;
  final Map<String, double> categoryBreakdown;
  final int transactionCount;

  MonthlyReport({
    required this.month,
    required this.year,
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
    required this.categoryBreakdown,
    required this.transactionCount,
  });
}

class ReportUtils {
  static MonthlyReport generateMonthlyReport(
    List<TransactionModel> transactions,
    int month,
    int year,
  ) {
    final monthTransactions = transactions.where((t) {
      final date = t.date;
      return date.month == month && date.year == year;
    }).toList();

    double totalIncome = 0;
    double totalExpense = 0;
    final Map<String, double> categoryBreakdown = {};

    for (final t in monthTransactions) {
      if (t.type == 'income') {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }

      categoryBreakdown[t.category] =
          (categoryBreakdown[t.category] ?? 0) + t.amount;
    }

    final netBalance = totalIncome - totalExpense;

    return MonthlyReport(
      month: month,
      year: year,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      netBalance: netBalance,
      categoryBreakdown: categoryBreakdown,
      transactionCount: monthTransactions.length,
    );
  }

  static List<MonthlyReport> generateYearlyReport(
    List<TransactionModel> transactions,
    int year,
  ) {
    final reports = <MonthlyReport>[];
    for (int month = 1; month <= 12; month++) {
      reports.add(generateMonthlyReport(transactions, month, year));
    }
    return reports;
  }

  static Map<String, dynamic> getFinancialInsights(
    List<TransactionModel> transactions,
  ) {
    if (transactions.isEmpty) {
      return {
        'topCategory': 'N/A',
        'averageMonthlyExpense': 0.0,
        'savingsRate': 0.0,
        'totalIncome': 0.0,
        'totalExpense': 0.0,
      };
    }

    double totalIncome = 0;
    double totalExpense = 0;
    final Map<String, double> categoryTotals = {};

    for (final t in transactions) {
      if (t.type == 'income') {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
        categoryTotals[t.category] =
            (categoryTotals[t.category] ?? 0) + t.amount;
      }
    }

    // Find top spending category
    String topCategory = 'N/A';
    double topAmount = 0;
    categoryTotals.forEach((category, amount) {
      if (amount > topAmount) {
        topAmount = amount;
        topCategory = category;
      }
    });

    // Calculate months count
    Set<String> months = {};
    for (final t in transactions) {
      months.add('${t.date.year}-${t.date.month}');
    }
    int monthCount = months.isEmpty ? 1 : months.length;

    final averageMonthlyExpense = totalExpense / monthCount;
    final savingsRate = totalIncome > 0
        ? ((totalIncome - totalExpense) / totalIncome) * 100
        : 0;

    return {
      'topCategory': topCategory,
      'averageMonthlyExpense': averageMonthlyExpense,
      'savingsRate': savingsRate,
      'totalIncome': totalIncome,
      'totalExpense': totalExpense,
      'monthCount': monthCount,
    };
  }
}
