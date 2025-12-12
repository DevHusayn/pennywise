import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 6)
class UserModel extends HiveObject {
  @HiveField(0)
  final String uid;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String fullName;

  @HiveField(3)
  final bool biometricEnabled;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final String? userName; // Username for display (nullable for existing users)

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    this.userName,
    this.biometricEnabled = false,
    required this.createdAt,
  });

  // Helper to get display userName with fallback
  String get displayUserName => userName ?? email.split('@').first;
}
