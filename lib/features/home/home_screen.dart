import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pennywise/data/models/debt_model.dart';
import 'package:pennywise/data/models/transaction_model.dart';
import 'package:pennywise/features/debts/add_debt_screen.dart';
import 'package:pennywise/features/transactions/add_transaction_screen.dart';
import 'package:pennywise/widgets/income_expense_chart.dart';
import 'package:pennywise/widgets/debts_pie_chart.dart';
import 'package:pennywise/features/transactions/transactions_list.dart';
import 'package:pennywise/app/providers.dart';
import 'package:pennywise/features/debts/debts_list.dart';
import 'package:pennywise/utils/currency_formatter.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Theme toggle
    final themeMode = ref.watch(themeModeProvider);
    Hive.box<TransactionModel>('transactions');
    final debtsBox = Hive.box<DebtModel>('debts');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  themeMode == ThemeMode.dark
                      ? ThemeMode.light
                      : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ValueListenableBuilder(
          valueListenable: Hive.box<TransactionModel>(
            'transactions',
          ).listenable(),
          builder: (context, Box<TransactionModel> tBox, _) {
            final transactions = tBox.values.toList();
            final totalIncome = transactions
                .where((t) => t.type == "income")
                .fold(0.0, (sum, t) => sum + t.amount);
            final totalExpense = transactions
                .where((t) => t.type == "expense")
                .fold(0.0, (sum, t) => sum + t.amount);
            final balance = totalIncome - totalExpense;

            final debts = debtsBox.values.toList();
            final totalOwedToMe = debts
                .where((d) => d.isOwedToMe && !d.isPaid)
                .fold(0.0, (sum, d) => sum + d.amount);
            final totalIOwe = debts
                .where((d) => !d.isOwedToMe && !d.isPaid)
                .fold(0.0, (sum, d) => sum + d.amount);

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Balance", style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      CurrencyFormatter.formatWithSymbol(balance),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Income & Expense
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryCard("Income", totalIncome, Colors.green),
                      _buildSummaryCard("Expense", totalExpense, Colors.red),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Debts Summary
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryCard(
                        "Owed to Me",
                        totalOwedToMe,
                        Colors.blue,
                      ),
                      _buildSummaryCard("I Owe", totalIOwe, Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    "Income vs Expense Chart",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 200,
                    child: IncomeExpenseChart(
                      income: totalIncome,
                      expense: totalExpense,
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    "Debts Overview",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 200,
                    child: DebtsPieChart(
                      owedToMe: totalOwedToMe,
                      iOwe: totalIOwe,
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    "Recent Transactions",
                    style: TextStyle(fontSize: 18),
                  ),
                  const TransactionsList(),

                  const SizedBox(height: 20),
                  const Text("Debts", style: TextStyle(fontSize: 18)),
                  const DebtsList(),
                ],
              ),
            );
          },
        ),
      ),

      // Floating Buttons for Adding Transactions and Debts
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "addTransaction",
            child: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: "addDebt",
            child: const Icon(Icons.attach_money),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddDebtScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper for summary cards
  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Color.fromARGB(
            (0.15 * 255).round(),
            (color.r * 255.0).round(),
            (color.g * 255.0).round(),
            (color.b * 255.0).round(),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              CurrencyFormatter.formatWithSymbol(amount),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
