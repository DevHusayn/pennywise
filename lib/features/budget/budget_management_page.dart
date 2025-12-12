import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/transaction_model.dart';
import '../../app/providers.dart';
import '../../utils/currency_formatter.dart';

class BudgetManagementPage extends ConsumerStatefulWidget {
  const BudgetManagementPage({super.key});

  @override
  ConsumerState<BudgetManagementPage> createState() =>
      _BudgetManagementPageState();
}

class _BudgetManagementPageState extends ConsumerState<BudgetManagementPage> {
  late TextEditingController categoryController;
  late TextEditingController limitController;

  @override
  void initState() {
    super.initState();
    categoryController = TextEditingController();
    limitController = TextEditingController();
  }

  @override
  void dispose() {
    categoryController.dispose();
    limitController.dispose();
    super.dispose();
  }

  void _showEditBudgetDialog(BudgetModel budget) {
    categoryController.text = budget.category;
    limitController.text = budget.monthlyLimit.toString();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'e.g., Food, Transport',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: limitController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monthly Limit (₦)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final amount = double.tryParse(limitController.text);
              if (categoryController.text.isEmpty || amount == null) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Invalid input')));
                return;
              }

              final updated = BudgetModel(
                id: budget.id,
                category: categoryController.text,
                monthlyLimit: amount,
                month: budget.month,
                year: budget.year,
                spent: budget.spent,
                isActive: budget.isActive,
                createdAt: budget.createdAt,
                userId: budget.userId,
              );

              ref.read(budgetsProvider.notifier).update(updated);
              categoryController.clear();
              limitController.clear();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddBudgetDialog() {
    categoryController.clear();
    limitController.clear();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'e.g., Food, Transport',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: limitController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monthly Limit (₦)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final amount = double.tryParse(limitController.text);
              if (categoryController.text.isEmpty || amount == null) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Invalid input')));
                return;
              }

              final userId = ref.read(authServiceProvider).currentUser?.uid;

              if (userId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please log in first')),
                );
                return;
              }

              final now = DateTime.now();

              final budget = BudgetModel(
                category: categoryController.text,
                monthlyLimit: amount,
                month: now.month,
                year: now.year,
                userId: userId,
              );

              ref.read(budgetsProvider.notifier).add(budget);
              categoryController.clear();
              limitController.clear();
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgets = ref.watch(budgetsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Management'),
        centerTitle: false,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<TransactionModel>(
          'transactions',
        ).listenable(),
        builder: (context, Box<TransactionModel> txBox, _) {
          final userId = ref.read(authServiceProvider).currentUser?.uid;
          return budgets.isEmpty
              ? const Center(child: Text('No budgets set. Add one!'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: budgets.length,
                  itemBuilder: (context, index) {
                    final budget = budgets[index];
                    final transactions = txBox.values
                        .where(
                          (t) =>
                              t.userId == userId &&
                              t.type == 'expense' &&
                              t.category.toLowerCase() ==
                                  budget.category.toLowerCase() &&
                              t.date.month == budget.month &&
                              t.date.year == budget.year,
                        )
                        .toList();
                    final spent = transactions.fold<double>(
                      0,
                      (sum, t) => sum + t.amount,
                    );
                    final percentage =
                        (spent / budget.monthlyLimit * 100).clamp(0, 100);
                    final isOverBudget = spent > budget.monthlyLimit;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  budget.category,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () {
                                        _showEditBudgetDialog(budget);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Delete Budget'),
                                            content: const Text(
                                                'Are you sure you want to delete this budget?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx),
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  ref
                                                      .read(budgetsProvider
                                                          .notifier)
                                                      .remove(budget.id);
                                                  Navigator.pop(ctx);
                                                },
                                                child: const Text(
                                                  'Delete',
                                                  style: TextStyle(
                                                      color: Colors.red),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: percentage / 100,
                              minHeight: 8,
                              color: isOverBudget ? Colors.red : Colors.green,
                              backgroundColor: Colors.grey.withValues(
                                alpha: 0.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${CurrencyFormatter.formatWithSymbol(spent)} / ${CurrencyFormatter.formatWithSymbol(budget.monthlyLimit)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  '${percentage.toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isOverBudget
                                        ? Colors.red
                                        : Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            if (isOverBudget)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Over budget by ${CurrencyFormatter.formatWithSymbol(spent - budget.monthlyLimit)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_budget',
        onPressed: _showAddBudgetDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
