import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'transaction_provider.dart';
//import '../../app/router/app_router.dart';
import '../../data/models/transaction_model.dart';

class TransactionListScreen extends ConsumerWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Transactions")),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add-transaction');
        },
        child: const Icon(Icons.add),
      ),
      body: transactions.isEmpty
          ? const Center(child: Text("No transactions yet"))
          : ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (_, i) {
                final TransactionModel t = transactions[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: t.type == "income"
                        ? Colors.green
                        : Colors.red,
                    child: Text(t.type == "income" ? "+" : "-"),
                  ),
                  title: Text("${t.category} • ₦${t.amount}"),
                  subtitle: Text(t.date.toString().split(" ")[0]),
                  trailing: Text(t.type),
                );
              },
            ),
    );
  }
}
