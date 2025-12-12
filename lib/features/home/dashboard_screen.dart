import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';

import '../../data/models/debt_model.dart';
import '../../data/models/transaction_model.dart';
import '../../app/providers.dart';
import '../../widgets/income_expense_chart.dart';
import '../../widgets/debts_pie_chart.dart';
import '../../widgets/smart_insights_widget.dart';
import '../auth/auth_service.dart';
import '../recurring/recurring_transaction_service.dart';
import '../../utils/haptic_helper.dart';
import '../../utils/category_helper.dart';
import '../../utils/currency_formatter.dart';
import '../budget/budget_management_page.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

String _getGreeting() {
  final hour = DateTime.now().hour;
  if (hour >= 5 && hour < 12) return 'Good Morning';
  if (hour >= 12 && hour < 17) return 'Good Afternoon';
  if (hour >= 17 && hour < 21) return 'Good Evening';
  return 'Good Night';
}

IconData _getGreetingIcon() {
  final hour = DateTime.now().hour;
  if (hour >= 5 && hour < 12) return Icons.wb_sunny;
  if (hour >= 12 && hour < 17) return Icons.wb_sunny_outlined;
  if (hour >= 17 && hour < 21) return Icons.wb_twilight;
  return Icons.nightlight_round;
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<AnimationController> _slideControllers;
  late List<Animation<Offset>> _slideAnimations;
  late PageController _summaryPageController;
  Timer? _autoScrollTimer;
  bool _isNetWorthVisible = true;
  bool _isBalanceVisible = true;
  bool _showRecentTransactions = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _summaryPageController = PageController(
      viewportFraction: 0.92,
      initialPage: 1000, // Start in middle for infinite scroll
    );

    // Create multiple animation controllers for staggered animations
    _slideControllers = List.generate(
      8,
      (index) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 800),
      ),
    );

    // Create slide animations from different directions
    _slideAnimations = [
      // Greeting - from left
      Tween<Offset>(begin: const Offset(-1.0, 0.0), end: Offset.zero).animate(
        CurvedAnimation(
            parent: _slideControllers[0], curve: Curves.easeOutCubic),
      ),
      // Balance card - from top
      Tween<Offset>(begin: const Offset(0.0, -1.0), end: Offset.zero).animate(
        CurvedAnimation(
            parent: _slideControllers[1], curve: Curves.easeOutCubic),
      ),
      // Net Worth card - from right
      Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(
        CurvedAnimation(
            parent: _slideControllers[2], curve: Curves.easeOutCubic),
      ),
      // Monthly Progress - from top (animates early)
      Tween<Offset>(begin: const Offset(0.0, -1.0), end: Offset.zero).animate(
        CurvedAnimation(
            parent: _slideControllers[3], curve: Curves.easeOutBack),
      ),
      // Charts - from left
      Tween<Offset>(begin: const Offset(-1.0, 0.0), end: Offset.zero).animate(
        CurvedAnimation(
            parent: _slideControllers[4], curve: Curves.easeOutCubic),
      ),
      // Smart Insights - from right
      Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(
        CurvedAnimation(
            parent: _slideControllers[5], curve: Curves.easeOutCubic),
      ),
      // Recent Transactions - from bottom
      Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero).animate(
        CurvedAnimation(
            parent: _slideControllers[6], curve: Curves.easeOutCubic),
      ),
      // Summary cards - from bottom (animates later)
      Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero).animate(
        CurvedAnimation(
            parent: _slideControllers[7], curve: Curves.easeOutCubic),
      ),
    ];

    // Refresh all providers on init to ensure userId filtering
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(transactionsProvider.notifier).refresh();
      ref.read(debtsProvider.notifier).refresh();
      ref.read(budgetsProvider.notifier).loadBudgets();
      ref
          .read(recurringTransactionsProvider.notifier)
          .loadRecurringTransactions();

      // Process due recurring transactions automatically
      try {
        final service = ref.read(recurringTransactionServiceProvider);
        final processed = await service.processDueRecurringTransactions();
        if (mounted && processed > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '$processed recurring transaction${processed > 1 ? 's' : ''} processed'),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } catch (e) {
        // Silent fail - don't interrupt user experience
      }

      // Recalculate budget spent amounts
      try {
        await ref.read(budgetsProvider.notifier).recalculateSpentAmounts();
      } catch (e) {
        // Silent fail
      }

      // Start staggered animations
      for (int i = 0; i < _slideControllers.length; i++) {
        Future.delayed(Duration(milliseconds: i * 200), () {
          if (mounted) _slideControllers[i].forward();
        });
      }

      // Start auto-scroll after initial animations complete
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (mounted) {
          _startAutoScroll();
        }
      });
    });
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_summaryPageController.hasClients && mounted) {
        final currentPage = (_summaryPageController.page ?? 1000).round();
        _summaryPageController.animateToPage(
          currentPage + 1,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _summaryPageController.dispose();
    _autoScrollTimer?.cancel();
    for (var controller in _slideControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _buildCarouselCard(
    BuildContext context,
    int cardIndex,
    double totalIncome,
    double totalExpense,
    double totalOwedToMe,
    double totalIOwe,
  ) {
    switch (cardIndex) {
      case 0: // Summary Card
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Summary",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        children: [
                          _buildSummaryCard(
                              "Income", totalIncome, Colors.green),
                          const SizedBox(width: 12),
                          _buildSummaryCard(
                              "Expense", totalExpense, Colors.red),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildSummaryCard(
                              "Owed to Me", totalOwedToMe, Colors.blue),
                          const SizedBox(width: 12),
                          _buildSummaryCard("I Owe", totalIOwe, Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      case 1: // Income vs Expense Chart
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Income vs Expense",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: IncomeExpenseChart(
                    income: totalIncome,
                    expense: totalExpense,
                  ),
                ),
              ],
            ),
          ),
        );
      case 2: // Debts Overview
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Debts Overview",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: (totalOwedToMe > 0 || totalIOwe > 0)
                      ? DebtsPieChart(owedToMe: totalOwedToMe, iOwe: totalIOwe)
                      : Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.3)),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.account_balance_wallet_outlined,
                                    size: 64,
                                    color: Colors.grey.withValues(alpha: 0.5)),
                                const SizedBox(height: 16),
                                Text('No Debts Yet',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey
                                            .withValues(alpha: 0.7))),
                                const SizedBox(height: 8),
                                Text('Track money you owe or are owed',
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey
                                            .withValues(alpha: 0.6))),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSummaryCard(String label, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              CurrencyFormatter.formatWithSymbol(amount),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getBalanceMessage(double balance, double totalIncome) {
    if (balance == 0) {
      return "Time to start earning!";
    }

    if (totalIncome == 0) {
      return balance >= 0 ? "You're in good shape!" : "Time to earn more!";
    }

    final balancePercentage = (balance / totalIncome) * 100;

    if (balancePercentage < 30) {
      return "Balance is low, consider spending wisely!";
    } else if (balance >= 0) {
      return "You're in good shape!";
    } else {
      return "Time to earn more!";
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final userData = ref.read(authServiceProvider).getCurrentUserData();
    final greeting = _getGreeting();
    final userName = userData?.displayUserName ?? 'User';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 2,
        shadowColor:
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        surfaceTintColor: Theme.of(context).colorScheme.surface,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getGreetingIcon(),
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      userName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.waving_hand,
                      color: Colors.amber,
                      size: 18,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  themeMode == ThemeMode.dark
                      ? ThemeMode.light
                      : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<TransactionModel>(
          'transactions',
        ).listenable(),
        builder: (context, Box<TransactionModel> tBox, _) {
          return ValueListenableBuilder(
            valueListenable: Hive.box<DebtModel>('debts').listenable(),
            builder: (context, Box<DebtModel> dBox, _) {
              final userData =
                  ref.read(authServiceProvider).getCurrentUserData();
              final currentUserId = userData?.uid ?? '';

              // Filter transactions by current user
              final transactions =
                  tBox.values.where((t) => t.userId == currentUserId).toList();
              final totalIncome = transactions
                  .where((t) => t.type == "income")
                  .fold(0.0, (sum, t) => sum + t.amount);
              final totalExpense = transactions
                  .where((t) => t.type == "expense")
                  .fold(0.0, (sum, t) => sum + t.amount);
              final balance = totalIncome - totalExpense;

              // Filter debts by current user
              final debts =
                  dBox.values.where((d) => d.userId == currentUserId).toList();
              final totalOwedToMe = debts
                  .where((d) => d.isOwedToMe && !d.isPaid)
                  .fold(0.0, (sum, d) => sum + d.amount);
              final totalIOwe = debts
                  .where((d) => !d.isOwedToMe && !d.isPaid)
                  .fold(0.0, (sum, d) => sum + d.amount);

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Balance & Net Worth Cards - Horizontal Scroll
                      SizedBox(
                        height: 160,
                        child: PageView(
                          padEnds: false,
                          controller: PageController(viewportFraction: 0.92),
                          children: [
                            // Balance Card
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: SlideTransition(
                                position: _slideAnimations[1],
                                child: FadeTransition(
                                  opacity: _slideControllers[1],
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Theme.of(context).colorScheme.primary,
                                          Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: 0.6),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              "Balance",
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.white70,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                IconButton(
                                                  icon: Icon(
                                                    _isBalanceVisible
                                                        ? Icons
                                                            .visibility_outlined
                                                        : Icons
                                                            .visibility_off_outlined,
                                                    color: Colors.white70,
                                                    size: 18,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      _isBalanceVisible =
                                                          !_isBalanceVisible;
                                                    });
                                                  },
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                ),
                                                const SizedBox(width: 8),
                                                Row(
                                                  children: [
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        color: Colors.white
                                                            .withValues(
                                                                alpha: 0.4),
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _isBalanceVisible
                                              ? CurrencyFormatter
                                                  .formatWithSymbol(balance)
                                              : "₦********",
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        Flexible(
                                          child: Text(
                                            _getBalanceMessage(
                                                balance, totalIncome),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.white70,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Net Worth Card
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: SlideTransition(
                                position: _slideAnimations[2],
                                child: FadeTransition(
                                  opacity: _slideControllers[2],
                                  child: _buildNetWorthCardWithDots(
                                      balance, totalOwedToMe, totalIOwe),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Monthly Progress - Slide from top
                      SlideTransition(
                        position: _slideAnimations[3],
                        child: FadeTransition(
                          opacity: _slideControllers[3],
                          child:
                              _buildMonthlyProgress(totalIncome, totalExpense),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Horizontal Scrolling Cards Section
                      SizedBox(
                        height: 280,
                        child: PageView.builder(
                          padEnds: false,
                          controller: _summaryPageController,
                          itemBuilder: (context, index) {
                            final cardIndex =
                                index % 3; // Cycle through 3 cards
                            return _buildCarouselCard(
                              context,
                              cardIndex,
                              totalIncome,
                              totalExpense,
                              totalOwedToMe,
                              totalIOwe,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Smart Insights - Slide from right
                      SlideTransition(
                        position: _slideAnimations[5],
                        child: FadeTransition(
                          opacity: _slideControllers[5],
                          child: const SmartInsightsWidget(),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Recent Transactions - Slide from bottom
                      SlideTransition(
                        position: _slideAnimations[6],
                        child: FadeTransition(
                          opacity: _slideControllers[6],
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Recent Transactions",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (transactions.isNotEmpty)
                                    TextButton(
                                      onPressed: () {
                                        HapticHelper.selection();
                                        setState(() {
                                          _showRecentTransactions =
                                              !_showRecentTransactions;
                                        });
                                      },
                                      child: Text(_showRecentTransactions
                                          ? "Hide"
                                          : "Show"),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (_showRecentTransactions)
                                ...transactions
                                    .take(5)
                                    .map((txn) => _buildTransactionTile(txn)),
                              const SizedBox(height: 32),
                              Center(
                                child: Text(
                                  'Built by Elhusayn',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[400],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: _buildSpeedDial(context),
    );
  }

  Widget _buildSpeedDial(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        HapticHelper.selection();
        _showQuickActions(context);
      },
      child: const Icon(Icons.add),
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildQuickActionButton(
                  context,
                  icon: Icons.add,
                  label: 'Income',
                  color: Colors.green,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/add-transaction');
                  },
                ),
                _buildQuickActionButton(
                  context,
                  icon: Icons.remove,
                  label: 'Expense',
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/add-transaction');
                  },
                ),
                _buildQuickActionButton(
                  context,
                  icon: Icons.handshake,
                  label: 'Debt',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/add-debt');
                  },
                ),
                _buildQuickActionButton(
                  context,
                  icon: Icons.savings,
                  label: 'Budget',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BudgetManagementPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        HapticHelper.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 70,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNetWorthCardWithDots(
      double balance, double owedToMe, double iOwe) {
    final netWorth = balance + owedToMe - iOwe;
    final isPositive = netWorth >= 0;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPositive
              ? [Colors.green.shade400, Colors.green.shade600]
              : [Colors.red.shade400, Colors.red.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:
                (isPositive ? Colors.green : Colors.red).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Net Worth',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      _isNetWorthVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.white70,
                      size: 16,
                    ),
                    onPressed: () {
                      setState(() {
                        _isNetWorthVisible = !_isNetWorthVisible;
                      });
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Text(
            _isNetWorthVisible
                ? CurrencyFormatter.formatWithSymbol(netWorth.abs())
                : '₦********',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            netWorth == 0
                ? 'Time to start earning!'
                : (isPositive
                    ? 'Great! You\'re ahead'
                    : 'Work on increasing income'),
            style: const TextStyle(
              fontSize: 9,
              color: Colors.white70,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.arrow_downward,
                              color: Colors.white70, size: 10),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              'Owed',
                              style: const TextStyle(
                                fontSize: 8,
                                color: Colors.white70,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isNetWorthVisible
                            ? CurrencyFormatter.formatWithSymbol(owedToMe,
                                showDecimals: false)
                            : '₦****',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.arrow_upward,
                              color: Colors.white70, size: 10),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              'I owe',
                              style: const TextStyle(
                                fontSize: 8,
                                color: Colors.white70,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isNetWorthVisible
                            ? CurrencyFormatter.formatWithSymbol(iOwe,
                                showDecimals: false)
                            : '₦****',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(TransactionModel txn) {
    final categoryData = CategoryHelper.getCategoryData(txn.category);
    final isIncome = txn.type.toLowerCase() == 'income';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: categoryData.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            categoryData.icon,
            color: categoryData.color,
            size: 24,
          ),
        ),
        title: Text(
          txn.category,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          '${txn.date.day}/${txn.date.month}/${txn.date.year}',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        trailing: Text(
          '${isIncome ? '+' : '-'}${CurrencyFormatter.formatWithSymbol(txn.amount)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isIncome ? Colors.green : Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _buildMonthlyProgress(double income, double expense) {
    final now = DateTime.now();
    final monthName = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ][now.month - 1];

    final totalActivity = income + expense;
    final savingsRate = totalActivity > 0
        ? ((income - expense) / income * 100).clamp(0, 100)
        : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.shade50,
            Colors.blue.shade50,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.purple.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$monthName Progress',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple.shade700,
                ),
              ),
              Icon(
                Icons.calendar_today,
                color: Colors.purple.shade400,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Savings Rate',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${savingsRate.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: savingsRate > 20 ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: savingsRate > 20
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  savingsRate > 20 ? Icons.trending_up : Icons.trending_flat,
                  color: savingsRate > 20 ? Colors.green : Colors.orange,
                  size: 32,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: savingsRate / 100,
              minHeight: 8,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                savingsRate > 20 ? Colors.green : Colors.orange,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildProgressStat('Income', income, Colors.green),
              _buildProgressStat('Expenses', expense, Colors.red),
              _buildProgressStat('Saved', income - expense, Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStat(String label, double amount, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          CurrencyFormatter.formatWithSymbol(amount.abs(), showDecimals: false),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
