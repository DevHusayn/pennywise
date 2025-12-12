import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
// Temporarily commented out due to Android build issues
// import 'package:printing/printing.dart';

import '../data/models/transaction_model.dart';

class ExportUtils {
  static Future<String> exportTransactionsToCsv(
    List<TransactionModel> txns,
  ) async {
    final buffer = StringBuffer();
    buffer.writeln('id,amount,type,category,date,note');
    for (final t in txns) {
      final line =
          '"${t.id}",${t.amount},${t.type},"${t.category}","${t.date.toIso8601String()}","${t.note.replaceAll('"', '""')}"';
      buffer.writeln(line);
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/transactions_export_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    await file.writeAsString(buffer.toString());
    return file.path;
  }

  static Future<String> exportTransactionsToPdf(
    List<TransactionModel> txns,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) => [
          pw.Header(level: 0, child: pw.Text('Transactions Export')),
          pw.TableHelper.fromTextArray(
            data: <List<String>>[
              <String>['ID', 'Amount', 'Type', 'Category', 'Date', 'Note'],
              ...txns.map(
                (t) => [
                  t.id,
                  t.amount.toStringAsFixed(2),
                  t.type,
                  t.category,
                  t.date.toIso8601String(),
                  t.note,
                ],
              ),
            ],
          ),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/transactions_export_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  /// Share transactions as a PDF via the platform share sheet (uses `printing`).
  static Future<String> shareTransactionsAsPdf(
    List<TransactionModel> txns,
  ) async {
    // Temporarily save to file instead of using Printing.sharePdf
    // TODO: Re-enable printing package once Android build issue is resolved
    return await exportTransactionsToPdf(txns);
  }
}
