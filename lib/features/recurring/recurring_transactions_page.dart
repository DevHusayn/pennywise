import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/recurring_transaction_model.dart';
import '../../app/providers.dart';
import '../../utils/currency_formatter.dart';
import '../auth/auth_service.dart';
import 'recurring_transaction_service.dart';

class RecurringTransactionsPage extends ConsumerStatefulWidget {
  const RecurringTransactionsPage({super.key});

  @override
  ConsumerState<RecurringTransactionsPage> createState() =>
      _RecurringTransactionsPageState();
}

class _RecurringTransactionsPageState
    extends ConsumerState<RecurringTransactionsPage> {
  late TextEditingController amountController;
  late TextEditingController categoryController;
  late TextEditingController noteController;
  String selectedType = 'expense';
  String selectedFrequency = 'monthly';
  DateTime selectedNextDueDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController();
    categoryController = TextEditingController();
    noteController = TextEditingController();
  }

  @override
  void dispose() {
    amountController.dispose();
    categoryController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void _showEditRecurringDialog(RecurringTransactionModel recurring) {
    amountController.text = recurring.amount.toString();
    categoryController.text = recurring.category;
    noteController.text = recurring.note;
    selectedType = recurring.type;
    selectedFrequency = recurring.frequency;
    selectedNextDueDate = recurring.nextDueDate;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Recurring Transaction'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'income', child: Text('Income')),
                    DropdownMenuItem(value: 'expense', child: Text('Expense')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedType = v ?? 'expense'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (₦)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration:
                      const InputDecoration(labelText: 'Note (optional)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedFrequency,
                  decoration: const InputDecoration(labelText: 'Frequency'),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                    DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                    DropdownMenuItem(value: 'yearly', child: Text('Yearly')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedFrequency = v ?? 'monthly'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: const Text('Next Due Date'),
                  subtitle: Text(
                    '${selectedNextDueDate.year}-${selectedNextDueDate.month.toString().padLeft(2, '0')}-${selectedNextDueDate.day.toString().padLeft(2, '0')}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedNextDueDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedNextDueDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text);
                if (categoryController.text.isEmpty || amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invalid input')));
                  return;
                }

                final updated = RecurringTransactionModel(
                  id: recurring.id,
                  type: selectedType,
                  amount: amount,
                  category: categoryController.text,
                  note: noteController.text,
                  frequency: selectedFrequency,
                  nextDueDate: selectedNextDueDate,
                  lastExecuted: recurring.lastExecuted,
                  isActive: recurring.isActive,
                  createdAt: recurring.createdAt,
                  userId: recurring.userId,
                );

                ref
                    .read(recurringTransactionsProvider.notifier)
                    .update(updated);
                amountController.clear();
                categoryController.clear();
                noteController.clear();
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddRecurringDialog() {
    amountController.clear();
    categoryController.clear();
    noteController.clear();
    selectedType = 'expense';
    selectedFrequency = 'monthly';
    selectedNextDueDate = DateTime.now();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Recurring Transaction'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'income', child: Text('Income')),
                    DropdownMenuItem(value: 'expense', child: Text('Expense')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedType = v ?? 'expense'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (₦)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration:
                      const InputDecoration(labelText: 'Note (optional)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedFrequency,
                  decoration: const InputDecoration(labelText: 'Frequency'),
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                    DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                    DropdownMenuItem(value: 'yearly', child: Text('Yearly')),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => selectedFrequency = v ?? 'monthly'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: const Text('Next Due Date'),
                  subtitle: Text(
                    '${selectedNextDueDate.year}-${selectedNextDueDate.month.toString().padLeft(2, '0')}-${selectedNextDueDate.day.toString().padLeft(2, '0')}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedNextDueDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedNextDueDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text);
                if (categoryController.text.isEmpty || amount == null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                      const SnackBar(content: Text('Invalid input')));
                  return;
                }

                final userId = ref.read(authServiceProvider).currentUser?.uid;

                if (userId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please log in first')),
                  );
                  Navigator.pop(context);
                  return;
                }

                final transaction = RecurringTransactionModel(
                  type: selectedType,
                  amount: amount,
                  category: categoryController.text,
                  note: noteController.text,
                  frequency: selectedFrequency,
                  nextDueDate: selectedNextDueDate,
                  userId: userId,
                );

                ref
                    .read(recurringTransactionsProvider.notifier)
                    .add(transaction);
                amountController.clear();
                categoryController.clear();
                noteController.clear();
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recurringTransactions = ref.watch(recurringTransactionsProvider);
    final dueCount = recurringTransactions
        .where((r) => r.isActive && r.nextDueDate.isBefore(DateTime.now()))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring Transactions'),
        centerTitle: false,
        actions: [
          if (dueCount > 0)
            TextButton.icon(
              onPressed: () async {
                final service = ref.read(recurringTransactionServiceProvider);
                final processed =
                    await service.processDueRecurringTransactions();

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Processed $processed recurring transaction(s)'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.play_arrow, color: Colors.white),
              label: Text(
                'Process $dueCount Due',
                style: const TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: recurringTransactions.isEmpty
          ? const Center(child: Text('No recurring transactions set'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: recurringTransactions.length,
              itemBuilder: (context, index) {
                final recurring = recurringTransactions[index];
                final isDue = recurring.isActive &&
                    recurring.nextDueDate.isBefore(DateTime.now());

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: isDue ? Colors.orange.withValues(alpha: 0.1) : null,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        if (isDue)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              '⏰ Due - Ready to Process',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (isDue) const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              recurring.type == 'income'
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: recurring.type == 'income'
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    recurring.category,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (recurring.note.isNotEmpty)
                                    Text(
                                      recurring.note,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Next: ${recurring.nextDueDate.toString().split(' ')[0]} • ${recurring.frequency}',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  if (recurring.lastExecuted != null)
                                    Text(
                                      'Last: ${recurring.lastExecuted!.toString().split(' ')[0]}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyFormatter.formatWithSymbol(
                                      recurring.amount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Switch(
                                  value: recurring.isActive,
                                  onChanged: (value) {
                                    final updated = RecurringTransactionModel(
                                      id: recurring.id,
                                      type: recurring.type,
                                      amount: recurring.amount,
                                      category: recurring.category,
                                      note: recurring.note,
                                      frequency: recurring.frequency,
                                      nextDueDate: recurring.nextDueDate,
                                      lastExecuted: recurring.lastExecuted,
                                      isActive: value,
                                      createdAt: recurring.createdAt,
                                      userId: recurring.userId,
                                    );
                                    ref
                                        .read(recurringTransactionsProvider
                                            .notifier)
                                        .update(updated);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () =>
                                  _showEditRecurringDialog(recurring),
                              icon: const Icon(Icons.edit, size: 16),
                              label: const Text('Edit'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text(
                                        'Delete Recurring Transaction'),
                                    content: const Text(
                                        'Are you sure you want to delete this recurring transaction?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          ref
                                              .read(
                                                  recurringTransactionsProvider
                                                      .notifier)
                                              .remove(recurring.id);
                                          Navigator.pop(ctx);
                                        },
                                        child: const Text(
                                          'Delete',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.delete, size: 16),
                              label: const Text('Delete'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_recurring',
        onPressed: _showAddRecurringDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
