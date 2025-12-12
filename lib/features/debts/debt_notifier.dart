import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/debt_model.dart';
import '../../data/repositories/debt_repository.dart';

class DebtNotifier extends StateNotifier<List<DebtModel>> {
  final DebtRepository repo;

  DebtNotifier(this.repo) : super([]) {
    loadDebts();
  }

  Future<void> loadDebts() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      final list = await repo.getDebtsForUser(userId);
      state = list;
    }
  }

  Future<void> refresh() => loadDebts();

  Future<void> add(DebtModel debt) async {
    await repo.addDebt(debt);
    state = [...state, debt];
  }

  Future<void> update(DebtModel debt) async {
    await repo.updateDebt(debt);
    state = [
      for (final d in state)
        if (d.id == debt.id) debt else d,
    ];
  }

  Future<void> remove(String id) async {
    await repo.deleteDebt(id);
    state = state.where((d) => d.id != id).toList();
  }

  Future<void> togglePaid(String id) async {
    final idx = state.indexWhere((d) => d.id == id);
    if (idx == -1) return;
    final d = state[idx];
    final updated = DebtModel(
      id: d.id,
      personName: d.personName,
      amount: d.amount,
      isOwedToMe: d.isOwedToMe,
      isPaid: !d.isPaid,
      dueDate: d.dueDate,
      note: d.note,
      userId: d.userId,
    );
    await repo.updateDebt(updated);
    state = [
      for (final item in state)
        if (item.id == id) updated else item,
    ];
  }
}
