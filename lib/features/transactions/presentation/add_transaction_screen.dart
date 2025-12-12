import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../data/models/transaction_model.dart';
import '../../../utils/category_icons.dart';
import '../../auth/auth_service.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  String type = "income";
  String category = "General";

  final uuid = Uuid();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Transaction")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),

            const SizedBox(height: 12),

            // TYPE
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Type"),
              initialValue: type,
              items: const [
                DropdownMenuItem(value: "income", child: Text("Income")),
                DropdownMenuItem(value: "expense", child: Text("Expense")),
              ],
              onChanged: (v) {
                setState(() {
                  type = v!;
                  // Reset category when type changes
                  category = type == 'income'
                      ? CategoryIcons.getIncomeCategories()[0]
                      : CategoryIcons.getExpenseCategories()[0];
                });
              },
            ),

            const SizedBox(height: 12),

            // CATEGORY
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Category"),
              initialValue: category,
              items: (type == 'income'
                      ? CategoryIcons.getIncomeCategories()
                      : CategoryIcons.getExpenseCategories())
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Icon(CategoryIcons.getIcon(cat),
                                size: 20, color: CategoryIcons.getColor(cat)),
                            const SizedBox(width: 12),
                            Text(cat),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => category = v!),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: "Note (Optional)"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                await save();
              },
              child: const Text("Save Transaction"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> save() async {
    final amount = double.tryParse(amountController.text);

    if (amount == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter a valid amount")));
      return;
    }

    final userId = ref.read(authServiceProvider).currentUser?.uid;

    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in first')),
      );
      return;
    }

    final txn = TransactionModel(
      id: uuid.v4(),
      amount: amount,
      type: type,
      category: category,
      date: DateTime.now(),
      note: noteController.text,
      userId: userId,
    );

    // Call the notifier to add the transaction. If the notifier method is
    // asynchronous it should handle awaiting internally; popping the screen
    // immediately is acceptable for this UI flow.
    final notifier = ref.read(transactionsProvider.notifier);
    notifier.add(txn);

    if (!mounted) return;
    Navigator.pop(context);
  }
}
