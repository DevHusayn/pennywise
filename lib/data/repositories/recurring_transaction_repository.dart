import 'package:hive/hive.dart';
import '../models/recurring_transaction_model.dart';

class RecurringTransactionRepository {
  Box<RecurringTransactionModel>? _box;

  Box<RecurringTransactionModel> get box {
    _box ??= Hive.box<RecurringTransactionModel>('recurring_transactions');
    return _box!;
  }

  Future<void> addRecurringTransaction(
    RecurringTransactionModel transaction,
  ) async {
    await box.add(transaction);
  }

  Future<void> updateRecurringTransaction(
    RecurringTransactionModel transaction,
  ) async {
    final idx = box.values.toList().indexWhere((t) => t.id == transaction.id);
    if (idx != -1) {
      await box.putAt(idx, transaction);
    }
  }

  Future<void> deleteRecurringTransaction(String id) async {
    final idx = box.values.toList().indexWhere((t) => t.id == id);
    if (idx != -1) await box.deleteAt(idx);
  }

  Future<List<RecurringTransactionModel>> getAllRecurringTransactions() async {
    return box.values.toList();
  }

  Future<List<RecurringTransactionModel>> getRecurringTransactionsForUser(
    String userId,
  ) async {
    return box.values.where((t) => t.userId == userId).toList();
  }

  Future<List<RecurringTransactionModel>>
      getActiveRecurringTransactions() async {
    return box.values.where((t) => t.isActive).toList();
  }

  Future<List<RecurringTransactionModel>> getActiveRecurringTransactionsForUser(
      String userId) async {
    return box.values.where((t) => t.userId == userId && t.isActive).toList();
  }

  Future<List<RecurringTransactionModel>> getDueRecurringTransactions() async {
    final now = DateTime.now();
    return box.values
        .where((t) => t.isActive && t.nextDueDate.isBefore(now))
        .toList();
  }

  Future<List<RecurringTransactionModel>> getDueRecurringTransactionsForUser(
    String userId,
  ) async {
    final now = DateTime.now();
    return box.values
        .where((t) =>
            t.userId == userId && t.isActive && t.nextDueDate.isBefore(now))
        .toList();
  }
}
