import 'package:hive/hive.dart';

part 'savings_goal_model.g.dart';

@HiveType(typeId: 6)
class SavingsGoalModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double targetAmount;

  @HiveField(3)
  double currentAmount;

  @HiveField(4)
  DateTime targetDate;

  @HiveField(5)
  String? description;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  String userId;

  @HiveField(8)
  String? iconName;

  @HiveField(9)
  int? colorValue;

  @HiveField(10)
  bool isCompleted;

  SavingsGoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0,
    required this.targetDate,
    this.description,
    required this.createdAt,
    required this.userId,
    this.iconName,
    this.colorValue,
    this.isCompleted = false,
  });

  double get progress =>
      targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;

  double get remaining => targetAmount - currentAmount;

  int get daysRemaining {
    final now = DateTime.now();
    return targetDate.difference(now).inDays;
  }

  bool get isOverdue => DateTime.now().isAfter(targetDate) && !isCompleted;

  double get dailyRequiredAmount {
    if (isCompleted || daysRemaining <= 0) return 0;
    return remaining / daysRemaining;
  }
}
