import 'package:hive/hive.dart';
import '../models/debt_model.dart';

class DebtRepository {
  static const boxName = 'debts';

  Future<Box<DebtModel>> _box() async {
    // If box is already open, return it; otherwise open it
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<DebtModel>(boxName);
    }
    return await Hive.openBox<DebtModel>(boxName);
  }

  Future<void> addDebt(DebtModel debt) async {
    final box = await _box();
    await box.put(debt.id, debt);
  }

  Future<void> updateDebt(DebtModel debt) async {
    final box = await _box();
    await box.put(debt.id, debt);
  }

  Future<void> deleteDebt(String id) async {
    final box = await _box();
    await box.delete(id);
  }

  Future<List<DebtModel>> getAllDebts() async {
    final box = await _box();
    return box.values.toList();
  }

  Future<List<DebtModel>> getDebtsForUser(String userId) async {
    final box = await _box();
    return box.values.where((debt) => debt.userId == userId).toList();
  }
}
