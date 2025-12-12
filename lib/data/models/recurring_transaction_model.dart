import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'recurring_transaction_model.g.dart';

@HiveType(typeId: 5)
class RecurringTransactionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String type; // income or expense

  @HiveField(2)
  double amount;

  @HiveField(3)
  String category;

  @HiveField(4)
  String note;

  @HiveField(5)
  String frequency; // daily, weekly, monthly, yearly

  @HiveField(6)
  DateTime nextDueDate;

  @HiveField(7)
  DateTime? lastExecuted;

  @HiveField(8)
  bool isActive;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  String userId; // Firebase user ID

  RecurringTransactionModel({
    String? id,
    required this.type,
    required this.amount,
    required this.category,
    required this.note,
    required this.frequency,
    required this.nextDueDate,
    this.lastExecuted,
    this.isActive = true,
    DateTime? createdAt,
    required this.userId,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();
}
