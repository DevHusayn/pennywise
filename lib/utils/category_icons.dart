import 'package:flutter/material.dart';

class CategoryIcons {
  static const Map<String, IconData> icons = {
    'General': Icons.category,
    'Food': Icons.restaurant,
    'Transport': Icons.directions_car,
    'Bills': Icons.receipt_long,
    'Shopping': Icons.shopping_bag,
    'Entertainment': Icons.movie,
    'Health': Icons.local_hospital,
    'Education': Icons.school,
    'Salary': Icons.payments,
    'Investment': Icons.trending_up,
    'Gift': Icons.card_giftcard,
    'Other': Icons.more_horiz,
  };

  static const Map<String, Color> colors = {
    'General': Colors.blue,
    'Food': Colors.orange,
    'Transport': Colors.green,
    'Bills': Colors.red,
    'Shopping': Colors.purple,
    'Entertainment': Colors.pink,
    'Health': Colors.teal,
    'Education': Colors.indigo,
    'Salary': Colors.amber,
    'Investment': Colors.cyan,
    'Gift': Colors.deepPurple,
    'Other': Colors.grey,
  };

  static IconData getIcon(String category) {
    return icons[category] ?? Icons.category;
  }

  static Color getColor(String category) {
    return colors[category] ?? Colors.blue;
  }

  static List<String> getAllCategories() {
    return icons.keys.toList();
  }

  static List<String> getExpenseCategories() {
    return [
      'Food',
      'Transport',
      'Bills',
      'Shopping',
      'Entertainment',
      'Health',
      'Education',
      'Other',
    ];
  }

  static List<String> getIncomeCategories() {
    return [
      'Salary',
      'Investment',
      'Gift',
      'Other',
    ];
  }
}
