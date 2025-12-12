import 'package:hive/hive.dart';

part 'debt_model.g.dart';

@HiveType(typeId: 2)
class DebtModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String personName;

  @HiveField(2)
  double amount;

  @HiveField(3)
  bool isOwedToMe;

  @HiveField(4)
  DateTime dueDate;

  @HiveField(5)
  String note;

  @HiveField(6)
  bool isPaid;

  @HiveField(7)
  String userId; // Firebase user ID

  DebtModel({
    required this.id,
    required this.personName,
    required this.amount,
    required this.isOwedToMe,
    required this.dueDate,
    this.note = '',
    this.isPaid = false,
    required this.userId,
  });
}
