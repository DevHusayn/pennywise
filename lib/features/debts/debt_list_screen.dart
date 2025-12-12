import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../../data/models/debt_model.dart';
import 'add_debt_screen.dart';

class DebtListScreen extends ConsumerWidget {
  const DebtListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debts = ref.watch(debtsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Debts")),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddDebtScreen()),
        ),
      ),
      body: debts.isEmpty
          ? const Center(child: Text("No debts yet"))
          : ListView.builder(
              itemCount: debts.length,
              itemBuilder: (_, i) => DebtTile(debt: debts[i]),
            ),
    );
  }
}

class DebtTile extends ConsumerWidget {
  final DebtModel debt;
  const DebtTile({required this.debt, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: Icon(
        debt.isOwedToMe ? Icons.arrow_downward : Icons.arrow_upward,
        color: debt.isOwedToMe ? Colors.green : Colors.red,
      ),
      title: Text("${debt.personName} - ₦${debt.amount}"),
      subtitle: Text(debt.note),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Toggle paid/unpaid
          Checkbox(
            value: debt.isPaid,
            onChanged: (_) {
              ref.read(debtsProvider.notifier).togglePaid(debt.id);
            },
          ),
          // Delete
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              ref.read(debtsProvider.notifier).remove(debt.id);
            },
          ),
        ],
      ),
    );
  }
}
