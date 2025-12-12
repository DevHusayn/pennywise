import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/models/transaction_model.dart';

class TransactionNotifier extends StateNotifier<List<TransactionModel>> {
  final TransactionRepository repo;

  TransactionNotifier(this.repo) : super([]) {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      final list = await repo.getTransactionsForUser(userId);
      state = list;
    }
  }

  Future<void> refresh() => loadTransactions();

  Future<void> add(TransactionModel txn) async {
    await repo.addTransaction(txn);
    state = [...state, txn];
  }

  Future<void> update(TransactionModel txn) async {
    await repo.updateTransaction(txn);
    state = [
      for (final t in state)
        if (t.id == txn.id) txn else t,
    ];
  }

  Future<void> remove(String id) async {
    await repo.deleteTransaction(id);
    state = state.where((t) => t.id != id).toList();
  }
}
