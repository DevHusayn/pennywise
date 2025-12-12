import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/models/transaction_model.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

final transactionsProvider =
    StateNotifierProvider<TransactionsNotifier, List<dynamic>>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return TransactionsNotifier(repo);
});

class TransactionsNotifier extends StateNotifier<List<TransactionModel>> {
  final TransactionRepository repo;

  TransactionsNotifier(this.repo) : super([]) {
    _init();
  }

  Future<void> _init() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      state = await repo.getTransactionsForUser(userId);
    }
  }

  void refresh() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      state = await repo.getTransactionsForUser(userId);
    }
  }
}
