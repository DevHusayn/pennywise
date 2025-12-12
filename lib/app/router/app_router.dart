import 'package:flutter/material.dart';
import 'package:pennywise/features/auth/forgot_password_screen.dart';
import 'package:pennywise/features/auth/login_screen.dart';
import 'package:pennywise/features/auth/sign_up_screen.dart';
import 'package:pennywise/features/auth/welcome_screen.dart';
import 'package:pennywise/features/debts/add_debt_screen.dart';
import 'package:pennywise/features/debts/debt_list_screen.dart';
import 'package:pennywise/features/transactions/add_transaction_screen.dart';
import 'package:pennywise/features/transactions/transaction_list_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/biometric_lock_screen.dart';
import '../../features/home/main_navigation.dart';

class AppRouter {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String lock = '/lock';
  static const String home = '/home';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());

      case lock:
        return MaterialPageRoute(builder: (_) => const BiometricLockScreen());

      case home:
        return MaterialPageRoute(builder: (_) => const MainNavigation());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case signUp:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());

      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());

      case '/transactions':
        return MaterialPageRoute(builder: (_) => const TransactionListScreen());

      case '/add-transaction':
        return MaterialPageRoute(builder: (_) => const AddTransactionScreen());
      case '/debts':
        return MaterialPageRoute(builder: (_) => const DebtListScreen());

      case '/add-debt':
        return MaterialPageRoute(builder: (_) => const AddDebtScreen());

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text("404 - Screen not found")),
          ),
        );
    }
  }
}
