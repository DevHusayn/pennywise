import 'package:hive/hive.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  static const boxName = 'transactions';

  Future<Box<TransactionModel>> _box() async {
    // If box is already open, return it; otherwise open it
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<TransactionModel>(boxName);
    }
    return await Hive.openBox<TransactionModel>(boxName);
  }

  Future<void> addTransaction(TransactionModel txn) async {
    final box = await _box();
    await box.put(txn.id, txn);
  }

  Future<void> updateTransaction(TransactionModel txn) async {
    final box = await _box();
    await box.put(txn.id, txn);
  }

  Future<void> deleteTransaction(String id) async {
    final box = await _box();
    await box.delete(id);
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final box = await _box();
    return box.values.toList();
  }

  Future<List<TransactionModel>> getTransactionsForUser(String userId) async {
    final box = await _box();
    return box.values.where((txn) => txn.userId == userId).toList();
  }
}
