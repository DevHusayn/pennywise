import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../data/models/transaction_model.dart';
import '../../utils/category_helper.dart';
import '../../utils/haptic_helper.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/empty_state_widget.dart';
import '../auth/auth_service.dart';
import 'edit_transaction_screen.dart';

class EnhancedTransactionListScreen extends ConsumerStatefulWidget {
  const EnhancedTransactionListScreen({super.key});

  @override
  ConsumerState<EnhancedTransactionListScreen> createState() =>
      _EnhancedTransactionListScreenState();
}

class _EnhancedTransactionListScreenState
    extends ConsumerState<EnhancedTransactionListScreen>
    with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  String _filterType = 'all'; // all, income, expense
  late AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transactions"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              HapticHelper.selection();
              _showSearchBar();
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              HapticHelper.selection();
              setState(() => _filterType = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All')),
              const PopupMenuItem(value: 'income', child: Text('Income Only')),
              const PopupMenuItem(
                  value: 'expense', child: Text('Expense Only')),
            ],
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<TransactionModel>('transactions').listenable(),
        builder: (context, Box<TransactionModel> box, _) {
          final userData = ref.read(authServiceProvider).getCurrentUserData();
          final currentUserId = userData?.uid ?? '';

          var transactions = box.values
              .where((t) => t.userId == currentUserId)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          // Apply filters
          if (_filterType != 'all') {
            transactions = transactions
                .where((t) => t.type.toLowerCase() == _filterType)
                .toList();
          }

          if (_searchQuery.isNotEmpty) {
            transactions = transactions
                .where((t) =>
                    t.category
                        .toLowerCase()
                        .contains(_searchQuery.toLowerCase()) ||
                    t.note.toLowerCase().contains(_searchQuery.toLowerCase()))
                .toList();
          }

          if (transactions.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.receipt_long,
              title: 'No Transactions Yet',
              description:
                  'Start tracking your finances by adding your first transaction',
              actionLabel: 'Add Transaction',
              onActionPressed: () {
                Navigator.pushNamed(context, '/add-transaction');
              },
            );
          }

          // Group by date
          final groupedTransactions = _groupByDate(transactions);

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groupedTransactions.length,
            itemBuilder: (context, index) {
              final entry = groupedTransactions.entries.elementAt(index);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  ...entry.value.map((txn) => _buildTransactionTile(txn, box)),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: ScaleTransition(
        scale: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _fabController, curve: Curves.easeOut),
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            HapticHelper.lightImpact();
            Navigator.pushNamed(context, '/add-transaction');
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Transaction'),
        ),
      ),
    );
  }

  Map<String, List<TransactionModel>> _groupByDate(
      List<TransactionModel> transactions) {
    final grouped = <String, List<TransactionModel>>{};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final txn in transactions) {
      final txnDate = DateTime(txn.date.year, txn.date.month, txn.date.day);
      String key;

      if (txnDate == today) {
        key = 'Today';
      } else if (txnDate == yesterday) {
        key = 'Yesterday';
      } else if (now.difference(txnDate).inDays < 7) {
        key = 'This Week';
      } else if (txnDate.year == now.year && txnDate.month == now.month) {
        key = 'This Month';
      } else {
        key = '${_getMonthName(txnDate.month)} ${txnDate.year}';
      }

      grouped.putIfAbsent(key, () => []).add(txn);
    }

    return grouped;
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  Widget _buildTransactionTile(
      TransactionModel txn, Box<TransactionModel> box) {
    final categoryData = CategoryHelper.getCategoryData(txn.category);
    final isIncome = txn.type.toLowerCase() == 'income';

    return Slidable(
      key: ValueKey(txn.id),
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              HapticHelper.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditTransactionScreen(txn: txn),
                ),
              );
            },
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: (context) {
              HapticHelper.heavyImpact();
              _deleteTransaction(context, txn, box);
            },
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Hero(
            tag: 'transaction_${txn.id}',
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: categoryData.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                categoryData.icon,
                color: categoryData.color,
                size: 24,
              ),
            ),
          ),
          title: Text(
            txn.category,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          subtitle: txn.note.isNotEmpty
              ? Text(
                  txn.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                )
              : null,
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}${CurrencyFormatter.formatWithSymbol(txn.amount)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isIncome ? Colors.green : Colors.red,
                ),
              ),
              Text(
                '${txn.date.hour.toString().padLeft(2, '0')}:${txn.date.minute.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteTransaction(
      BuildContext context, TransactionModel txn, Box<TransactionModel> box) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content:
            const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              box.delete(txn.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Transaction deleted'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showSearchBar() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Transactions'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter category or note...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            setState(() => _searchQuery = value);
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _searchQuery = '');
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
