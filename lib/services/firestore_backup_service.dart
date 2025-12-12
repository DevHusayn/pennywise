import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import '../data/models/transaction_model.dart';
import '../data/models/debt_model.dart';
import '../data/models/budget_model.dart';
import '../data/models/recurring_transaction_model.dart';

class FirestoreBackupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // ============ BACKUP (Upload to Firestore) ============

  Future<void> backupAllData() async {
    if (_userId == null) throw Exception('User not logged in');

    await Future.wait([
      backupTransactions(),
      backupDebts(),
      backupBudgets(),
      backupRecurringTransactions(),
    ]);
  }

  Future<void> backupTransactions() async {
    if (_userId == null) return;

    final box = Hive.box<TransactionModel>('transactions');
    final userTransactions =
        box.values.where((t) => t.userId == _userId).toList();

    final batch = _firestore.batch();
    for (final transaction in userTransactions) {
      final docRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('transactions')
          .doc(transaction.id);

      batch.set(docRef, {
        'id': transaction.id,
        'amount': transaction.amount,
        'type': transaction.type,
        'category': transaction.category,
        'date': Timestamp.fromDate(transaction.date),
        'note': transaction.note,
        'userId': transaction.userId,
      });
    }
    await batch.commit();
  }

  Future<void> backupDebts() async {
    if (_userId == null) return;

    final box = Hive.box<DebtModel>('debts');
    final userDebts = box.values.where((d) => d.userId == _userId).toList();

    final batch = _firestore.batch();
    for (final debt in userDebts) {
      final docRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('debts')
          .doc(debt.id);

      batch.set(docRef, {
        'id': debt.id,
        'personName': debt.personName,
        'amount': debt.amount,
        'isOwedToMe': debt.isOwedToMe,
        'dueDate': Timestamp.fromDate(debt.dueDate),
        'note': debt.note,
        'isPaid': debt.isPaid,
        'userId': debt.userId,
      });
    }
    await batch.commit();
  }

  Future<void> backupBudgets() async {
    if (_userId == null) return;

    final box = Hive.box<BudgetModel>('budgets');
    final userBudgets = box.values.where((b) => b.userId == _userId).toList();

    final batch = _firestore.batch();
    for (final budget in userBudgets) {
      final docRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets')
          .doc(budget.id);

      batch.set(docRef, {
        'id': budget.id,
        'category': budget.category,
        'monthlyLimit': budget.monthlyLimit,
        'spent': budget.spent,
        'month': budget.month,
        'year': budget.year,
        'createdAt': Timestamp.fromDate(budget.createdAt),
        'isActive': budget.isActive,
        'userId': budget.userId,
      });
    }
    await batch.commit();
  }

  Future<void> backupRecurringTransactions() async {
    if (_userId == null) return;

    final box = Hive.box<RecurringTransactionModel>('recurring_transactions');
    final userRecurring = box.values.where((r) => r.userId == _userId).toList();

    final batch = _firestore.batch();
    for (final recurring in userRecurring) {
      final docRef = _firestore
          .collection('users')
          .doc(_userId)
          .collection('recurring_transactions')
          .doc(recurring.id);

      batch.set(docRef, {
        'id': recurring.id,
        'type': recurring.type,
        'amount': recurring.amount,
        'category': recurring.category,
        'note': recurring.note,
        'frequency': recurring.frequency,
        'nextDueDate': Timestamp.fromDate(recurring.nextDueDate),
        'lastExecuted': recurring.lastExecuted != null
            ? Timestamp.fromDate(recurring.lastExecuted!)
            : null,
        'isActive': recurring.isActive,
        'createdAt': Timestamp.fromDate(recurring.createdAt),
        'userId': recurring.userId,
      });
    }
    await batch.commit();
  }

  // ============ RESTORE (Download from Firestore) ============

  Future<void> restoreAllData() async {
    if (_userId == null) throw Exception('User not logged in');

    await Future.wait([
      restoreTransactions(),
      restoreDebts(),
      restoreBudgets(),
      restoreRecurringTransactions(),
    ]);
  }

  Future<void> restoreTransactions() async {
    if (_userId == null) return;

    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('transactions')
        .get();

    final box = Hive.box<TransactionModel>('transactions');
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final transaction = TransactionModel(
        id: data['id'],
        amount: (data['amount'] as num).toDouble(),
        type: data['type'],
        category: data['category'],
        date: (data['date'] as Timestamp).toDate(),
        note: data['note'] ?? '',
        userId: data['userId'],
      );
      await box.put(transaction.id, transaction);
    }
  }

  Future<void> restoreDebts() async {
    if (_userId == null) return;

    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('debts')
        .get();

    final box = Hive.box<DebtModel>('debts');
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final debt = DebtModel(
        id: data['id'],
        personName: data['personName'],
        amount: (data['amount'] as num).toDouble(),
        isOwedToMe: data['isOwedToMe'],
        dueDate: (data['dueDate'] as Timestamp).toDate(),
        note: data['note'] ?? '',
        isPaid: data['isPaid'] ?? false,
        userId: data['userId'],
      );
      await box.put(debt.id, debt);
    }
  }

  Future<void> restoreBudgets() async {
    if (_userId == null) return;

    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('budgets')
        .get();

    final box = Hive.box<BudgetModel>('budgets');
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final budget = BudgetModel(
        id: data['id'],
        category: data['category'],
        monthlyLimit: (data['monthlyLimit'] as num).toDouble(),
        spent: (data['spent'] as num?)?.toDouble() ?? 0,
        month: data['month'],
        year: data['year'],
        createdAt: (data['createdAt'] as Timestamp).toDate(),
        isActive: data['isActive'] ?? true,
        userId: data['userId'],
      );
      await box.put(budget.id, budget);
    }
  }

  Future<void> restoreRecurringTransactions() async {
    if (_userId == null) return;

    final snapshot = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('recurring_transactions')
        .get();

    final box = Hive.box<RecurringTransactionModel>('recurring_transactions');
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final recurring = RecurringTransactionModel(
        id: data['id'],
        type: data['type'],
        amount: (data['amount'] as num).toDouble(),
        category: data['category'],
        note: data['note'] ?? '',
        frequency: data['frequency'],
        nextDueDate: (data['nextDueDate'] as Timestamp).toDate(),
        lastExecuted: data['lastExecuted'] != null
            ? (data['lastExecuted'] as Timestamp).toDate()
            : null,
        isActive: data['isActive'] ?? true,
        createdAt: (data['createdAt'] as Timestamp).toDate(),
        userId: data['userId'],
      );
      await box.put(recurring.id, recurring);
    }
  }

  // ============ SYNC (Check last modified) ============

  Future<DateTime?> getLastBackupTime() async {
    if (_userId == null) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('metadata')
          .doc('last_backup')
          .get();

      if (doc.exists) {
        final timestamp = doc.data()?['timestamp'] as Timestamp?;
        return timestamp?.toDate();
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<void> updateLastBackupTime() async {
    if (_userId == null) return;

    await _firestore
        .collection('users')
        .doc(_userId)
        .collection('metadata')
        .doc('last_backup')
        .set({
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // ============ AUTO SYNC ============

  Future<void> autoSync() async {
    // Backup data to cloud
    await backupAllData();
    await updateLastBackupTime();
  }
}
