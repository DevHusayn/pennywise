import 'package:hive/hive.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  Box<BudgetModel>? _box;

  Box<BudgetModel> get box {
    _box ??= Hive.box<BudgetModel>('budgets');
    return _box!;
  }

  Future<void> addBudget(BudgetModel budget) async {
    await box.add(budget);
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await budget.save();
  }

  Future<void> deleteBudget(String id) async {
    final idx = box.values.toList().indexWhere((b) => b.id == id);
    if (idx != -1) await box.deleteAt(idx);
  }

  Future<List<BudgetModel>> getAllBudgets() async {
    return box.values.toList();
  }

  Future<List<BudgetModel>> getBudgetsForUser(String userId) async {
    return box.values.where((budget) => budget.userId == userId).toList();
  }

  Future<List<BudgetModel>> getBudgetsForMonth(
      int month, int year, String userId) async {
    return box.values
        .where((b) =>
            b.userId == userId &&
            b.month == month &&
            b.year == year &&
            b.isActive)
        .toList();
  }

  Future<BudgetModel?> getBudgetByCategory(
    String category,
    int month,
    int year,
    String userId,
  ) async {
    final list = box.values.toList();
    try {
      return list.firstWhere(
        (b) =>
            b.userId == userId &&
            b.category == category &&
            b.month == month &&
            b.year == year,
      );
    } catch (e) {
      return null;
    }
  }
}
