import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../debts/debts_list.dart';
import '../debts/add_debt_screen.dart';

class DebtsPage extends ConsumerWidget {
  const DebtsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text("Debts"), centerTitle: false),
      body: const Padding(padding: EdgeInsets.all(16.0), child: DebtsList()),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_debt',
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const AddDebtScreen()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
