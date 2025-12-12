import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pennywise/data/models/transaction_model.dart';
import 'package:pennywise/app/providers.dart';

import 'edit_transaction_screen.dart';
import '../../utils/export_utils.dart';
import '../../utils/currency_formatter.dart';
import 'package:pennywise/widgets/category_pie_chart.dart';

class TransactionsList extends ConsumerStatefulWidget {
  const TransactionsList({super.key});

  @override
  ConsumerState<TransactionsList> createState() => _TransactionsListState();
}

class _TransactionsListState extends ConsumerState<TransactionsList> {
  String _query = '';
  String _typeFilter = 'all';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search & filters
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search category or note',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: _typeFilter,
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All')),
                DropdownMenuItem(value: 'income', child: Text('Income')),
                DropdownMenuItem(value: 'expense', child: Text('Expense')),
              ],
              onChanged: (v) => setState(() => _typeFilter = v ?? 'all'),
            ),
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final box = Hive.box<TransactionModel>('transactions');
                final list = box.values.toList();
                await ExportUtils.exportTransactionsToCsv(list);
                if (!mounted) return;
                messenger.showSnackBar(
                  const SnackBar(content: Text('Exported CSV')),
                );
              },
              tooltip: 'Export CSV',
            ),
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final box = Hive.box<TransactionModel>('transactions');
                final list = box.values.toList();
                final path = await ExportUtils.shareTransactionsAsPdf(list);
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('PDF saved to $path')),
                );
              },
              tooltip: 'Save PDF',
            ),
          ],
        ),

        const SizedBox(height: 8),

        ValueListenableBuilder(
          valueListenable: Hive.box<TransactionModel>(
            'transactions',
          ).listenable(),
          builder: (context, Box<TransactionModel> box, _) {
            final all = box.values.toList().reversed.toList();

            // Apply filters
            final filtered = all.where((t) {
              if (_typeFilter != 'all' && t.type != _typeFilter) return false;
              if (_query.isNotEmpty) {
                final q = _query.toLowerCase();
                if (!t.category.toLowerCase().contains(q) &&
                    !t.note.toLowerCase().contains(q)) {
                  return false;
                }
              }
              return true;
            }).toList();

            if (filtered.isEmpty) return const Text('No transactions');

            // Category breakdown header
            final Map<String, double> byCategory = {};
            for (final t in all) {
              byCategory[t.category] = (byCategory[t.category] ?? 0) + t.amount;
            }

            return Column(
              children: [
                // Category breakdown: pie chart + list
                SizedBox(
                  height: 180,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: CategoryPieChart(data: byCategory),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: ListView(
                          children: byCategory.entries.map((e) {
                            return ListTile(
                              dense: true,
                              title: Text(e.key),
                              trailing: Text(
                                  CurrencyFormatter.formatWithSymbol(e.value)),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final t = filtered[i];
                    return ListTile(
                      title: Text(
                        '${t.category} - ${CurrencyFormatter.formatWithSymbol(t.amount)}',
                      ),
                      subtitle: Text(
                        '${t.type} • ${t.date.toLocal().toString().split(' ')[0]}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditTransactionScreen(txn: t),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              await ref
                                  .read(transactionsProvider.notifier)
                                  .remove(t.id);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
