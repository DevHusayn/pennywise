import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import 'package:pennywise/data/models/debt_model.dart';
import 'package:pennywise/data/models/transaction_model.dart';
import 'package:pennywise/data/models/budget_model.dart';
import 'package:pennywise/data/models/recurring_transaction_model.dart';
import '../data/repositories/transaction_repository.dart';
import '../data/repositories/debt_repository.dart';
import '../data/repositories/budget_repository.dart';
import '../data/repositories/recurring_transaction_repository.dart';
import '../features/transactions/transaction_notifier.dart';
import '../features/debts/debt_notifier.dart';
import 'package:flutter/material.dart';

// Repo Providers
final transactionRepositoryProvider = Provider(
  (ref) => TransactionRepository(),
);

final debtRepositoryProvider = Provider((ref) => DebtRepository());

final budgetRepositoryProvider = Provider((ref) => BudgetRepository());

final recurringTransactionRepositoryProvider = Provider(
  (ref) => RecurringTransactionRepository(),
);

// Notifier Providers
final transactionsProvider =
    StateNotifierProvider<TransactionNotifier, List<TransactionModel>>(
  (ref) => TransactionNotifier(ref.read(transactionRepositoryProvider)),
);

final debtsProvider = StateNotifierProvider<DebtNotifier, List<DebtModel>>(
  (ref) => DebtNotifier(ref.read(debtRepositoryProvider)),
);

// Budget and Recurring Transactions - simple state providers
final budgetsProvider =
    StateNotifierProvider<BudgetNotifier, List<BudgetModel>>(
  (ref) => BudgetNotifier(ref.read(budgetRepositoryProvider)),
);

final recurringTransactionsProvider = StateNotifierProvider<
    RecurringTransactionNotifier, List<RecurringTransactionModel>>(
  (ref) => RecurringTransactionNotifier(
    ref.read(recurringTransactionRepositoryProvider),
  ),
);

// Theme mode provider for dark/light mode toggle
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// Utility providers
final selectedDateRangeProvider = StateProvider<DateRange>(
  (ref) => DateRange.allTime,
);

enum DateRange { today, week, month, year, allTime }

class BudgetNotifier extends StateNotifier<List<BudgetModel>> {
  final BudgetRepository repo;

  BudgetNotifier(this.repo) : super([]) {
    loadBudgets();
  }

  Future<void> loadBudgets() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      final list = await repo.getBudgetsForUser(userId);
      state = list;
    }
  }

  Future<void> add(BudgetModel budget) async {
    await repo.addBudget(budget);
    state = [...state, budget];
  }

  Future<void> update(BudgetModel budget) async {
    await repo.updateBudget(budget);
    state = [
      for (final b in state)
        if (b.id == budget.id) budget else b,
    ];
  }

  Future<void> remove(String id) async {
    await repo.deleteBudget(id);
    state = state.where((b) => b.id != id).toList();
  }

  /// Recalculate spent amounts for all budgets based on current transactions
  Future<void> recalculateSpentAmounts() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    // Get all transactions
    final transactionsBox = Hive.box<TransactionModel>('transactions');
    final userTransactions = transactionsBox.values
        .where((t) => t.userId == userId && t.type == 'expense')
        .toList();

    // Update each budget
    final updatedBudgets = <BudgetModel>[];
    for (final budget in state) {
      // Calculate spent for this budget's category and time period
      final spent = userTransactions
          .where((t) =>
              t.category == budget.category &&
              t.date.month == budget.month &&
              t.date.year == budget.year)
          .fold(0.0, (sum, t) => sum + t.amount);

      if (spent != budget.spent) {
        final updated = BudgetModel(
          id: budget.id,
          category: budget.category,
          monthlyLimit: budget.monthlyLimit,
          spent: spent,
          month: budget.month,
          year: budget.year,
          createdAt: budget.createdAt,
          isActive: budget.isActive,
          userId: budget.userId,
        );
        await repo.updateBudget(updated);
        updatedBudgets.add(updated);
      } else {
        updatedBudgets.add(budget);
      }
    }
    state = updatedBudgets;
  }
}

class RecurringTransactionNotifier
    extends StateNotifier<List<RecurringTransactionModel>> {
  final RecurringTransactionRepository repo;

  RecurringTransactionNotifier(this.repo) : super([]) {
    loadRecurringTransactions();
  }

  Future<void> loadRecurringTransactions() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      final list = await repo.getRecurringTransactionsForUser(userId);
      state = list;
    }
  }

  Future<void> add(RecurringTransactionModel transaction) async {
    await repo.addRecurringTransaction(transaction);
    state = [...state, transaction];
  }

  Future<void> update(RecurringTransactionModel transaction) async {
    await repo.updateRecurringTransaction(transaction);
    state = [
      for (final t in state)
        if (t.id == transaction.id) transaction else t,
    ];
  }

  Future<void> remove(String id) async {
    await repo.deleteRecurringTransaction(id);
    state = state.where((t) => t.id != id).toList();
  }
}
