import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pennywise/data/models/user_model.dart';
import 'package:pennywise/data/models/debt_model.dart';
import 'package:pennywise/data/models/transaction_model.dart';
import 'package:pennywise/data/models/budget_model.dart';
import 'package:pennywise/data/models/recurring_transaction_model.dart';
import 'package:pennywise/services/notification_service.dart';
import 'firebase_options.dart';

import 'app/router/app_router.dart';
import 'app/theme/app_theme.dart';
import 'app/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive FIRST
  await Hive.initFlutter();

  Hive.registerAdapter(TransactionModelAdapter());
  Hive.registerAdapter(DebtModelAdapter());
  Hive.registerAdapter(BudgetModelAdapter());
  Hive.registerAdapter(RecurringTransactionModelAdapter());
  Hive.registerAdapter(UserModelAdapter());

  // Open boxes used directly by UI and repositories so `Hive.box(...)` works
  await Hive.openBox<TransactionModel>('transactions');
  await Hive.openBox<DebtModel>('debts');
  await Hive.openBox<BudgetModel>('budgets');
  await Hive.openBox<RecurringTransactionModel>('recurring_transactions');
  await Hive.openBox<UserModel>('users');

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Notification Service (with error handling)
  try {
    await NotificationService().initialize();
  } catch (e) {
    debugPrint('Notification service initialization failed: $e');
  }

  runApp(const ProviderScope(child: PennyWiseApp()));
}

class PennyWiseApp extends ConsumerWidget {
  const PennyWiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'PennyWise',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
