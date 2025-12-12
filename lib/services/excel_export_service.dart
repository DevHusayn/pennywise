import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../data/models/transaction_model.dart';
import '../data/models/debt_model.dart';
import '../data/models/budget_model.dart';

class ExcelExportService {
  Future<String> exportTransactionsToExcel(String userId) async {
    final box = Hive.box<TransactionModel>('transactions');
    final transactions = box.values.where((t) => t.userId == userId).toList();
    transactions.sort((a, b) => b.date.compareTo(a.date));

    final excel = Excel.createExcel();
    final sheet = excel['Transactions'];

    // Headers
    sheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Type'),
      TextCellValue('Category'),
      TextCellValue('Amount'),
      TextCellValue('Note'),
    ]);

    // Data
    for (final transaction in transactions) {
      sheet.appendRow([
        TextCellValue(DateFormat('yyyy-MM-dd').format(transaction.date)),
        TextCellValue(transaction.type.toUpperCase()),
        TextCellValue(transaction.category),
        DoubleCellValue(transaction.amount),
        TextCellValue(transaction.note),
      ]);
    }

    // Save file
    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'PennyWise_Transactions_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }

    return filePath;
  }

  Future<String> exportDebtsToExcel(String userId) async {
    final box = Hive.box<DebtModel>('debts');
    final debts = box.values.where((d) => d.userId == userId).toList();
    debts.sort((a, b) => a.dueDate.compareTo(b.dueDate));

    final excel = Excel.createExcel();
    final sheet = excel['Debts'];

    // Headers
    sheet.appendRow([
      TextCellValue('Person Name'),
      TextCellValue('Amount'),
      TextCellValue('Type'),
      TextCellValue('Due Date'),
      TextCellValue('Status'),
      TextCellValue('Note'),
    ]);

    // Data
    for (final debt in debts) {
      sheet.appendRow([
        TextCellValue(debt.personName),
        DoubleCellValue(debt.amount),
        TextCellValue(debt.isOwedToMe ? 'Owed to Me' : 'I Owe'),
        TextCellValue(DateFormat('yyyy-MM-dd').format(debt.dueDate)),
        TextCellValue(debt.isPaid ? 'Paid' : 'Unpaid'),
        TextCellValue(debt.note),
      ]);
    }

    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'PennyWise_Debts_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }

    return filePath;
  }

  Future<String> exportBudgetsToExcel(String userId) async {
    final box = Hive.box<BudgetModel>('budgets');
    final budgets = box.values.where((b) => b.userId == userId).toList();
    budgets.sort((a, b) => a.category.compareTo(b.category));

    final excel = Excel.createExcel();
    final sheet = excel['Budgets'];

    // Headers
    sheet.appendRow([
      TextCellValue('Category'),
      TextCellValue('Monthly Limit'),
      TextCellValue('Spent'),
      TextCellValue('Remaining'),
      TextCellValue('Usage %'),
      TextCellValue('Month'),
      TextCellValue('Year'),
    ]);

    // Data
    for (final budget in budgets) {
      final remaining = budget.monthlyLimit - budget.spent;
      final usage =
          (budget.spent / budget.monthlyLimit * 100).toStringAsFixed(1);

      sheet.appendRow([
        TextCellValue(budget.category),
        DoubleCellValue(budget.monthlyLimit),
        DoubleCellValue(budget.spent),
        DoubleCellValue(remaining),
        TextCellValue('$usage%'),
        IntCellValue(budget.month),
        IntCellValue(budget.year),
      ]);
    }

    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'PennyWise_Budgets_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }

    return filePath;
  }

  Future<String> exportFullReport(String userId) async {
    final transactionsBox = Hive.box<TransactionModel>('transactions');
    final debtsBox = Hive.box<DebtModel>('debts');
    final budgetsBox = Hive.box<BudgetModel>('budgets');

    final excel = Excel.createExcel();

    // TRANSACTIONS SHEET
    final transSheet = excel['Transactions'];
    final transactions =
        transactionsBox.values.where((t) => t.userId == userId).toList();
    transactions.sort((a, b) => b.date.compareTo(a.date));

    transSheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Type'),
      TextCellValue('Category'),
      TextCellValue('Amount'),
      TextCellValue('Note'),
    ]);

    for (final t in transactions) {
      transSheet.appendRow([
        TextCellValue(DateFormat('yyyy-MM-dd').format(t.date)),
        TextCellValue(t.type.toUpperCase()),
        TextCellValue(t.category),
        DoubleCellValue(t.amount),
        TextCellValue(t.note),
      ]);
    }

    // DEBTS SHEET
    final debtsSheet = excel['Debts'];
    final debts = debtsBox.values.where((d) => d.userId == userId).toList();

    debtsSheet.appendRow([
      TextCellValue('Person Name'),
      TextCellValue('Amount'),
      TextCellValue('Type'),
      TextCellValue('Due Date'),
      TextCellValue('Status'),
    ]);

    for (final d in debts) {
      debtsSheet.appendRow([
        TextCellValue(d.personName),
        DoubleCellValue(d.amount),
        TextCellValue(d.isOwedToMe ? 'Owed to Me' : 'I Owe'),
        TextCellValue(DateFormat('yyyy-MM-dd').format(d.dueDate)),
        TextCellValue(d.isPaid ? 'Paid' : 'Unpaid'),
      ]);
    }

    // BUDGETS SHEET
    final budgetsSheet = excel['Budgets'];
    final budgets = budgetsBox.values.where((b) => b.userId == userId).toList();

    budgetsSheet.appendRow([
      TextCellValue('Category'),
      TextCellValue('Limit'),
      TextCellValue('Spent'),
      TextCellValue('Remaining'),
    ]);

    for (final b in budgets) {
      budgetsSheet.appendRow([
        TextCellValue(b.category),
        DoubleCellValue(b.monthlyLimit),
        DoubleCellValue(b.spent),
        DoubleCellValue(b.monthlyLimit - b.spent),
      ]);
    }

    // SUMMARY SHEET
    final summarySheet = excel['Summary'];
    final totalIncome = transactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, t) => sum + t.amount);
    final totalExpense = transactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, t) => sum + t.amount);
    final balance = totalIncome - totalExpense;
    final totalOwed = debts
        .where((d) => d.isOwedToMe && !d.isPaid)
        .fold(0.0, (sum, d) => sum + d.amount);
    final totalIowe = debts
        .where((d) => !d.isOwedToMe && !d.isPaid)
        .fold(0.0, (sum, d) => sum + d.amount);

    summarySheet.appendRow([TextCellValue('Financial Summary')]);
    summarySheet.appendRow([TextCellValue('')]);
    summarySheet.appendRow(
        [TextCellValue('Total Income'), DoubleCellValue(totalIncome)]);
    summarySheet.appendRow(
        [TextCellValue('Total Expense'), DoubleCellValue(totalExpense)]);
    summarySheet
        .appendRow([TextCellValue('Balance'), DoubleCellValue(balance)]);
    summarySheet.appendRow([TextCellValue('')]);
    summarySheet.appendRow(
        [TextCellValue('Owed to Me'), DoubleCellValue(totalOwed)]);
    summarySheet
        .appendRow([TextCellValue('I Owe'), DoubleCellValue(totalIowe)]);
    summarySheet.appendRow([
      TextCellValue('Net Worth'),
      DoubleCellValue(balance + totalOwed - totalIowe)
    ]);

    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'PennyWise_Full_Report_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }

    return filePath;
  }
}
