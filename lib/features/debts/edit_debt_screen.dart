import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/models/debt_model.dart';
import '../../app/providers.dart';
import '../../services/notification_service.dart';

class EditDebtScreen extends ConsumerStatefulWidget {
  final DebtModel debt;
  const EditDebtScreen({super.key, required this.debt});

  @override
  ConsumerState<EditDebtScreen> createState() => _EditDebtScreenState();
}

class _EditDebtScreenState extends ConsumerState<EditDebtScreen> {
  late TextEditingController nameController;
  late TextEditingController amountController;
  late TextEditingController noteController;
  bool isOwedToMe = true;
  bool isPaid = false;
  late DateTime selectedDueDate;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.debt.personName);

    // Format initial amount with commas
    final formatter = NumberFormat('#,##0.##');
    amountController = TextEditingController(
      text: formatter.format(widget.debt.amount),
    );

    // Add listener for real-time comma formatting
    amountController.addListener(() {
      final text = amountController.text;
      if (text.isEmpty) return;

      // Remove commas to get raw number
      final rawText = text.replaceAll(',', '');
      final number = double.tryParse(rawText);

      if (number != null) {
        final formatted = formatter.format(number);
        if (formatted != text) {
          final cursorPos = amountController.selection.base.offset;
          final oldCommaCount =
              text.substring(0, cursorPos).split(',').length - 1;

          amountController.value = TextEditingValue(
            text: formatted,
            selection: TextSelection.collapsed(
              offset:
                  cursorPos + (formatted.split(',').length - 1 - oldCommaCount),
            ),
          );
        }
      }
    });

    noteController = TextEditingController(text: widget.debt.note);
    isOwedToMe = widget.debt.isOwedToMe;
    isPaid = widget.debt.isPaid;
    selectedDueDate = widget.debt.dueDate;
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final amount = double.tryParse(amountController.text.replaceAll(',', ''));
    if (amount == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    final updated = DebtModel(
      id: widget.debt.id,
      personName: nameController.text,
      amount: amount,
      isOwedToMe: isOwedToMe,
      isPaid: isPaid,
      dueDate: selectedDueDate,
      note: noteController.text,
      userId: widget.debt.userId,
    );

    await ref.read(debtsProvider.notifier).update(updated);

    // Update notifications
    try {
      await NotificationService().initialize();
      if (isPaid || updated.dueDate.isBefore(DateTime.now())) {
        // Cancel notifications if paid or overdue
        await NotificationService().cancelDebtReminder(updated.id);
      } else {
        // Reschedule notifications
        await NotificationService().cancelDebtReminder(updated.id);
        await NotificationService().scheduleDebtReminder(updated);
      }
    } catch (e) {
      debugPrint('Failed to update debt notifications: $e');
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => selectedDueDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Debt')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Person Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount *',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<bool>(
              initialValue: isOwedToMe,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: true, child: Text('Owed to Me')),
                DropdownMenuItem(value: false, child: Text('I Owe')),
              ],
              onChanged: (v) => setState(() => isOwedToMe = v ?? true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Due Date'),
              subtitle: Text(
                "${selectedDueDate.day}/${selectedDueDate.month}/${selectedDueDate.year}",
              ),
              leading: const Icon(Icons.calendar_today),
              trailing: const Icon(Icons.edit),
              onTap: _pickDueDate,
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Mark as Paid'),
              value: isPaid,
              onChanged: (value) => setState(() => isPaid = value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
