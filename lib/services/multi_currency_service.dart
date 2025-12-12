import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Currency {
  final String code;
  final String symbol;
  final String name;
  final IconData flag;

  const Currency({
    required this.code,
    required this.symbol,
    required this.name,
    required this.flag,
  });
}

class MultiCurrencyService {
  static const String _selectedCurrencyKey = 'selected_currency';
  static Currency? _cachedCurrency;

  static const List<Currency> supportedCurrencies = [
    Currency(
        code: 'NGN', symbol: '₦', name: 'Nigerian Naira', flag: Icons.flag),
    Currency(code: 'USD', symbol: '\$', name: 'US Dollar', flag: Icons.flag),
    Currency(code: 'EUR', symbol: '€', name: 'Euro', flag: Icons.flag),
    Currency(code: 'GBP', symbol: '£', name: 'British Pound', flag: Icons.flag),
    Currency(code: 'JPY', symbol: '¥', name: 'Japanese Yen', flag: Icons.flag),
    Currency(code: 'CNY', symbol: '¥', name: 'Chinese Yuan', flag: Icons.flag),
    Currency(code: 'INR', symbol: '₹', name: 'Indian Rupee', flag: Icons.flag),
    Currency(
        code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar', flag: Icons.flag),
    Currency(
        code: 'AUD',
        symbol: 'A\$',
        name: 'Australian Dollar',
        flag: Icons.flag),
    Currency(
        code: 'ZAR', symbol: 'R', name: 'South African Rand', flag: Icons.flag),
    Currency(
        code: 'KES', symbol: 'KSh', name: 'Kenyan Shilling', flag: Icons.flag),
    Currency(code: 'GHS', symbol: '₵', name: 'Ghanaian Cedi', flag: Icons.flag),
  ];

  // Get selected currency synchronously from cache, or default
  Currency getSelectedCurrencySync() {
    return _cachedCurrency ?? supportedCurrencies[0]; // Default to NGN
  }

  Future<Currency> getSelectedCurrency() async {
    if (_cachedCurrency != null) return _cachedCurrency!;

    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_selectedCurrencyKey) ?? 'NGN';
      _cachedCurrency = supportedCurrencies.firstWhere(
        (c) => c.code == code,
        orElse: () => supportedCurrencies[0],
      );
      return _cachedCurrency!;
    } catch (e) {
      // If SharedPreferences fails, return default
      _cachedCurrency = supportedCurrencies[0];
      return _cachedCurrency!;
    }
  }

  Future<void> setSelectedCurrency(String code) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_selectedCurrencyKey, code);
      _cachedCurrency = supportedCurrencies.firstWhere(
        (c) => c.code == code,
        orElse: () => supportedCurrencies[0],
      );
    } catch (e) {
      // Silent fail if SharedPreferences not available
    }
  }

  String formatAmount(double amount, Currency currency) {
    final formatted = amount.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '${currency.symbol}$formatted';
  }

  // Simple exchange rates (in production, fetch from API)
  static const Map<String, double> exchangeRates = {
    'NGN': 1.0,
    'USD': 0.0013,
    'EUR': 0.0012,
    'GBP': 0.0010,
    'JPY': 0.19,
    'CNY': 0.0094,
    'INR': 0.11,
    'CAD': 0.0018,
    'AUD': 0.0020,
    'ZAR': 0.024,
    'KES': 0.17,
    'GHS': 0.015,
  };

  double convert(double amount, String fromCurrency, String toCurrency) {
    final fromRate = exchangeRates[fromCurrency] ?? 1.0;
    final toRate = exchangeRates[toCurrency] ?? 1.0;
    return amount * (toRate / fromRate);
  }
}
