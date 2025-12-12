import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 4)
class BudgetModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String category;

  @HiveField(2)
  double monthlyLimit;

  @HiveField(3)
  double spent;

  @HiveField(4)
  int month; // 1-12

  @HiveField(5)
  int year;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  bool isActive;

  @HiveField(8)
  String userId; // Firebase user ID

  BudgetModel({
    String? id,
    required this.category,
    required this.monthlyLimit,
    this.spent = 0,
    required this.month,
    required this.year,
    DateTime? createdAt,
    this.isActive = true,
    required this.userId,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();
}
