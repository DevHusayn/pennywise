import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/recurring_transaction_model.dart';
import '../../data/models/transaction_model.dart';
import '../../app/providers.dart';
import '../auth/auth_service.dart';
import 'package:uuid/uuid.dart';

class RecurringTransactionService {
  final Ref ref;

  RecurringTransactionService(this.ref);

  /// Process all due recurring transactions and create actual transactions
  Future<int> processDueRecurringTransactions() async {
    final recurringRepo = ref.read(recurringTransactionRepositoryProvider);
    final transactionNotifier = ref.read(transactionsProvider.notifier);

    final userId = ref.read(authServiceProvider).currentUser?.uid;
    if (userId == null) return 0;

    final dueTransactions =
        await recurringRepo.getDueRecurringTransactionsForUser(userId);
    int processed = 0;

    for (final recurring in dueTransactions) {
      // Create actual transaction
      final transaction = TransactionModel(
        id: const Uuid().v4(),
        type: recurring.type,
        amount: recurring.amount,
        category: recurring.category,
        note: '${recurring.note} (Auto)',
        date: DateTime.now(),
        userId: userId,
      );

      await transactionNotifier.add(transaction);

      // Update recurring transaction with next due date
      final nextDueDate = _calculateNextDueDate(
        recurring.nextDueDate,
        recurring.frequency,
      );

      final updated = RecurringTransactionModel(
        id: recurring.id,
        type: recurring.type,
        amount: recurring.amount,
        category: recurring.category,
        note: recurring.note,
        frequency: recurring.frequency,
        nextDueDate: nextDueDate,
        lastExecuted: DateTime.now(),
        isActive: recurring.isActive,
        createdAt: recurring.createdAt,
        userId: recurring.userId,
      );

      await recurringRepo.updateRecurringTransaction(updated);
      processed++;
    }

    // Refresh the recurring transactions list
    if (processed > 0) {
      await ref
          .read(recurringTransactionsProvider.notifier)
          .loadRecurringTransactions();
    }

    return processed;
  }

  DateTime _calculateNextDueDate(DateTime currentDueDate, String frequency) {
    final now = DateTime.now();
    DateTime nextDate = currentDueDate;

    switch (frequency) {
      case 'daily':
        // Add days until we're in the future
        while (nextDate.isBefore(now)) {
          nextDate = DateTime(
            nextDate.year,
            nextDate.month,
            nextDate.day + 1,
          );
        }
        break;

      case 'weekly':
        // Add 7 days until we're in the future
        while (nextDate.isBefore(now)) {
          nextDate = DateTime(
            nextDate.year,
            nextDate.month,
            nextDate.day + 7,
          );
        }
        break;

      case 'monthly':
        // Add months until we're in the future
        while (nextDate.isBefore(now)) {
          nextDate = DateTime(
            nextDate.year,
            nextDate.month + 1,
            nextDate.day,
          );
        }
        break;

      case 'yearly':
        // Add years until we're in the future
        while (nextDate.isBefore(now)) {
          nextDate = DateTime(
            nextDate.year + 1,
            nextDate.month,
            nextDate.day,
          );
        }
        break;
    }

    return nextDate;
  }
}

// Provider for the service
final recurringTransactionServiceProvider =
    Provider<RecurringTransactionService>((ref) {
  return RecurringTransactionService(ref);
});
