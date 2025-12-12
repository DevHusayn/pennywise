import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/transaction_model.dart';
import 'transaction_provider.dart';
import '../auth/auth_service.dart';
import '../../utils/haptic_helper.dart';
import '../../widgets/success_animation.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _type = "expense"; // default
  String _category = "General";
  DateTime _date = DateTime.now();

  final uuid = const Uuid();

  final categories = [
    "Food",
    "Transport",
    "Bills",
    "Shopping",
    "Salary",
    "Business",
    "Gift",
    "General",
  ];

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      initialDate: _date,
    );

    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> saveTransaction() async {
    final userId = ref.read(authServiceProvider).currentUser?.uid;

    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in first')),
      );
      return;
    }

    final repo = ref.read(transactionRepositoryProvider);

    final model = TransactionModel(
      id: uuid.v4(),
      amount: double.tryParse(_amountController.text) ?? 0.0,
      type: _type,
      category: _category,
      date: _date,
      note: _noteController.text,
      userId: userId,
    );

    await repo.addTransaction(model);
    ref.read(transactionsProvider.notifier).refresh();

    if (!mounted) return;
    HapticHelper.success();
    showSuccessDialog(
      context,
      'Transaction added successfully!',
      onComplete: () {
        if (mounted) Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Transaction")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(label: Text("Amount")),
            ),
            const SizedBox(height: 15),

            // Type selector
            DropdownButtonFormField(
              initialValue: _type,
              items: const [
                DropdownMenuItem(value: "income", child: Text("Income")),
                DropdownMenuItem(value: "expense", child: Text("Expense")),
              ],
              onChanged: (v) => setState(() => _type = v!),
              decoration: const InputDecoration(label: Text("Type")),
            ),
            const SizedBox(height: 15),

            DropdownButtonFormField(
              initialValue: _category,
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
              decoration: const InputDecoration(label: Text("Category")),
            ),
            const SizedBox(height: 15),

            ListTile(
              title: Text("Date: ${_date.toString().split(' ')[0]}"),
              trailing: const Icon(Icons.calendar_month),
              onTap: pickDate,
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _noteController,
              decoration: const InputDecoration(label: Text("Note (optional)")),
            ),
            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: saveTransaction,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
