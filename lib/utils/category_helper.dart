import 'package:flutter/material.dart';

class CategoryHelper {
  static final Map<String, CategoryData> categories = {
    // Income
    'salary': CategoryData(Icons.work, Colors.green),
    'business': CategoryData(Icons.business_center, Colors.teal),
    'investment': CategoryData(Icons.trending_up, Colors.blue),
    'freelance': CategoryData(Icons.laptop, Colors.cyan),
    'gift': CategoryData(Icons.card_giftcard, Colors.pink),
    'other income': CategoryData(Icons.attach_money, Colors.lightGreen),

    // Expense
    'food': CategoryData(Icons.restaurant, Colors.orange),
    'transport': CategoryData(Icons.directions_car, Colors.blue),
    'shopping': CategoryData(Icons.shopping_bag, Colors.purple),
    'entertainment': CategoryData(Icons.movie, Colors.deepPurple),
    'bills': CategoryData(Icons.receipt_long, Colors.red),
    'health': CategoryData(Icons.local_hospital, Colors.pink),
    'education': CategoryData(Icons.school, Colors.indigo),
    'groceries': CategoryData(Icons.shopping_cart, Colors.green),
    'utilities': CategoryData(Icons.electrical_services, Colors.amber),
    'rent': CategoryData(Icons.home, Colors.brown),
    'insurance': CategoryData(Icons.security, Colors.blueGrey),
    'savings': CategoryData(Icons.savings, Colors.teal),
    'other': CategoryData(Icons.more_horiz, Colors.grey),
  };

  static CategoryData getCategoryData(String category) {
    final key = category.toLowerCase();
    return categories[key] ?? CategoryData(Icons.category, Colors.grey);
  }

  static IconData getCategoryIcon(String category) {
    return getCategoryData(category).icon;
  }

  static Color getCategoryColor(String category) {
    return getCategoryData(category).color;
  }
}

class CategoryData {
  final IconData icon;
  final Color color;

  CategoryData(this.icon, this.color);
}
