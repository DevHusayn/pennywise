import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/transaction_model.dart';
import 'package:pennywise/app/providers.dart';

class EditTransactionScreen extends ConsumerStatefulWidget {
  final TransactionModel txn;
  const EditTransactionScreen({super.key, required this.txn});

  @override
  ConsumerState<EditTransactionScreen> createState() =>
      _EditTransactionScreenState();
}

class _EditTransactionScreenState extends ConsumerState<EditTransactionScreen> {
  late TextEditingController amountController;
  late TextEditingController noteController;
  late String type;
  late String category;

  final uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController(
      text: widget.txn.amount.toString(),
    );
    noteController = TextEditingController(text: widget.txn.note);
    type = widget.txn.type;
    category = widget.txn.category;
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final amount = double.tryParse(amountController.text);
    if (amount == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    final edited = TransactionModel(
      id: widget.txn.id,
      amount: amount,
      type: type,
      category: category,
      date: widget.txn.date,
      note: noteController.text,
      userId: widget.txn.userId,
    );

    await ref.read(transactionsProvider.notifier).update(edited);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Transaction')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField(
              initialValue: type,
              items: const [
                DropdownMenuItem(value: 'income', child: Text('Income')),
                DropdownMenuItem(value: 'expense', child: Text('Expense')),
              ],
              onChanged: (v) => setState(() => type = v!),
              decoration: const InputDecoration(labelText: 'Type'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
