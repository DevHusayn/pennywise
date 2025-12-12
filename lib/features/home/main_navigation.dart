import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dashboard_screen.dart';
import 'transactions_page.dart';
import 'debts_page.dart';
import 'enhanced_settings_page.dart';
import '../reports/monthly_reports_page.dart';
import '../budget/budget_management_page.dart';
import '../recurring/recurring_transactions_page.dart';

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    DashboardScreen(),
    TransactionsPage(),
    DebtsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigatedBottomBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index < _pages.length) {
            setState(() => _selectedIndex = index);
            return;
          }

          // Overflow: show more pages in a modal sheet
          showModalBottomSheet(
            context: context,
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.savings),
                    title: const Text('Budget'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BudgetManagementPage(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.repeat),
                    title: const Text('Recurring'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RecurringTransactionsPage(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.bar_chart),
                    title: const Text('Reports'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MonthlyReportsPage(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Settings'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(
                        context,
                      ).push(MaterialPageRoute(
                          builder: (_) => EnhancedSettingsPage()));
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class NavigatedBottomBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const NavigatedBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<NavigatedBottomBar> createState() => _NavigatedBottomBarState();
}

class _NavigatedBottomBarState extends State<NavigatedBottomBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(NavigatedBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: widget.currentIndex,
        onTap: widget.onTap,
        elevation: 8,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        items: [
          _buildNavItem(Icons.home, Icons.home_outlined, 'Dashboard', 0),
          _buildNavItem(Icons.receipt_long, Icons.receipt_long_outlined,
              'Transactions', 1),
          _buildNavItem(Icons.handshake, Icons.handshake_outlined, 'Debts', 2),
          _buildNavItem(Icons.more_horiz, Icons.more_horiz, 'More', 3),
        ],
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
      IconData activeIcon, IconData inactiveIcon, String label, int index) {
    final isSelected = widget.currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.all(isSelected ? 8 : 4),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(isSelected ? activeIcon : inactiveIcon),
      ),
      label: label,
    );
  }
}
