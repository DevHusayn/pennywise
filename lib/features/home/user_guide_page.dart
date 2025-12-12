import 'package:flutter/material.dart';

class UserGuidePage extends StatelessWidget {
  const UserGuidePage({super.key});

  Widget _buildGuideSection({required String title, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Guide"),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Welcome to PennyWise!",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Your complete guide to managing your finances effectively.",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            _buildGuideSection(
              title: "📊 Dashboard",
              content:
                  "Your financial overview at a glance. View total balance, income vs expenses, recent transactions, and debt summary. Use the Hide/Show toggle to manage transaction visibility.",
            ),
            _buildGuideSection(
              title: "💰 Transactions",
              content:
                  "Track all income and expenses. Add transactions with amount, category, and optional notes. Edit or delete any transaction by tapping on it. Filter by type (All/Income/Expense) and search by category or notes.",
            ),
            _buildGuideSection(
              title: "💳 Debts",
              content:
                  "Manage money you owe or are owed. Add debts with debtor name, amount, and type (Owing/Owed). Mark debts as settled when paid. Track who owes you and what you owe others.",
            ),
            _buildGuideSection(
              title: "🔄 Recurring Transactions",
              content:
                  "Automate regular income/expenses. Set up transactions that repeat daily, weekly, monthly, or yearly. Toggle active/inactive status. When due, tap 'Process Due' to create actual transactions automatically. Edit or delete anytime.",
            ),
            _buildGuideSection(
              title: "🎯 Budgets",
              content:
                  "Set spending limits by category. Create monthly budgets and track progress in real-time. The app automatically calculates spent amounts from your transactions. Edit limits or delete budgets as needed.",
            ),
            _buildGuideSection(
              title: "📈 Reports",
              content:
                  "Visualize your finances with charts. View spending by category, income vs expenses trends, and monthly summaries. Filter by date range to analyze specific periods.",
            ),
            _buildGuideSection(
              title: "🔐 Security",
              content:
                  "Your data is secure. Enable biometric authentication in your device settings. All data is stored locally and synced with your Firebase account. Log out anytime to secure your account.",
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline,
                          color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      const Text(
                        "Pro Tips",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTip(
                      "Use categories consistently for better budget tracking"),
                  _buildTip(
                      "Set up recurring transactions for bills and regular income"),
                  _buildTip(
                      "Review your reports monthly to identify spending patterns"),
                  _buildTip(
                      "Mark debts as settled promptly to keep accurate records"),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ", style: TextStyle(fontSize: 16)),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
