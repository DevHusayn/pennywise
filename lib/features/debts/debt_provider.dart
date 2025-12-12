import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/repositories/debt_repository.dart';
import '../../data/models/debt_model.dart';

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  return DebtRepository();
});

final debtsProvider = StateNotifierProvider<DebtsNotifier, List<DebtModel>>((
  ref,
) {
  final repo = ref.watch(debtRepositoryProvider);
  return DebtsNotifier(repo);
});

class DebtsNotifier extends StateNotifier<List<DebtModel>> {
  final DebtRepository repo;

  DebtsNotifier(this.repo) : super([]) {
    _init();
  }

  Future<void> _init() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      state = await repo.getDebtsForUser(userId);
    }
  }

  void refresh() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      state = await repo.getDebtsForUser(userId);
    }
  }

  Future<void> togglePaid(String id) async {
    // Find the debt, toggle paid, update repository and refresh state
    final index = state.indexWhere((d) => d.id == id);
    if (index == -1) return;

    final debt = state[index];
    final updated = DebtModel(
      id: debt.id,
      personName: debt.personName,
      amount: debt.amount,
      isOwedToMe: debt.isOwedToMe,
      dueDate: debt.dueDate,
      note: debt.note,
      isPaid: !debt.isPaid,
      userId: debt.userId,
    );

    await repo.updateDebt(updated);
    refresh();
  }

  Future<void> remove(String id) async {
    await repo.deleteDebt(id);
    refresh();
  }
}
