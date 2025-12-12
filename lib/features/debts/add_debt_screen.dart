import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../data/models/debt_model.dart';
import '../../services/notification_service.dart';
import '../auth/auth_service.dart';

class AddDebtScreen extends ConsumerStatefulWidget {
  const AddDebtScreen({super.key});

  @override
  ConsumerState<AddDebtScreen> createState() => _AddDebtScreenState();
}

class _AddDebtScreenState extends ConsumerState<AddDebtScreen> {
  final nameController = TextEditingController();
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  bool isOwedToMe = true;
  bool isPaid = false;
  DateTime selectedDueDate = DateTime.now().add(const Duration(days: 7));

  final uuid = Uuid();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Debt")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Person Name"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<bool>(
              initialValue: isOwedToMe,
              decoration: const InputDecoration(labelText: "Type"),
              items: const [
                DropdownMenuItem(value: true, child: Text("Owed to Me")),
                DropdownMenuItem(value: false, child: Text("I Owe")),
              ],
              onChanged: (v) => setState(() => isOwedToMe = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: "Note (Optional)"),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text("Due Date"),
              subtitle: Text(
                "${selectedDueDate.day}/${selectedDueDate.month}/${selectedDueDate.year}",
              ),
              leading: const Icon(Icons.calendar_today),
              trailing: const Icon(Icons.edit),
              onTap: _pickDueDate,
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text("Mark as Paid"),
              value: isPaid,
              onChanged: (value) => setState(() => isPaid = value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: saveDebt, child: const Text("Save Debt")),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => selectedDueDate = picked);
    }
  }

  void saveDebt() async {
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

    final debt = DebtModel(
      id: uuid.v4(),
      personName: nameController.text,
      amount: amount,
      isOwedToMe: isOwedToMe,
      isPaid: isPaid,
      dueDate: selectedDueDate,
      note: noteController.text,
      userId: userId,
    );

    ref.read(debtsProvider.notifier).add(debt);

    // Schedule notification reminder
    if (!isPaid) {
      try {
        await NotificationService().initialize();
        await NotificationService().scheduleDebtReminder(debt);
      } catch (e) {
        // Notification scheduling failed, but debt is still saved
        debugPrint('Failed to schedule debt reminder: $e');
      }
    }

    if (!mounted) return;
    Navigator.pop(context);
  }
}
