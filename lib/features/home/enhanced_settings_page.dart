import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/providers.dart';
import '../../app/router/app_router.dart';
import '../auth/auth_service.dart';
import '../../services/firestore_backup_service.dart';
import '../../services/notification_service.dart';
import '../../services/excel_export_service.dart';
import 'user_guide_page.dart';

class EnhancedSettingsPage extends ConsumerStatefulWidget {
  const EnhancedSettingsPage({super.key});

  @override
  ConsumerState<EnhancedSettingsPage> createState() =>
      _EnhancedSettingsPageState();
}

class _EnhancedSettingsPageState extends ConsumerState<EnhancedSettingsPage> {
  final _backupService = FirestoreBackupService();
  final _notificationService = NotificationService();
  final _exportService = ExcelExportService();
  final LocalAuthentication _localAuth = LocalAuthentication();

  bool _isBiometricEnabled = false;
  bool _biometricsAvailable = false;
  bool _debtRemindersEnabled = true;
  DateTime? _lastBackup;

  @override
  void initState() {
    super.initState();
    _initializeSettings();
  }

  Future<void> _initializeSettings() async {
    try {
      await _notificationService.initialize();
    } catch (e) {
      // Notification service may fail on some devices
    }

    try {
      _lastBackup = await _backupService.getLastBackupTime();
    } catch (e) {
      // No backup time available
    }

    try {
      _biometricsAvailable = await _localAuth.canCheckBiometrics;
      final userData = ref.read(authServiceProvider).getCurrentUserData();
      _isBiometricEnabled = userData?.biometricEnabled ?? false;
    } catch (e) {
      _biometricsAvailable = false;
    }

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final userId = ref.read(authServiceProvider).currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Settings"), centerTitle: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // APPEARANCE
            _buildSectionTitle('Appearance'),
            Card(
              child: ListTile(
                title: const Text("Theme"),
                subtitle: Text(
                    themeMode == ThemeMode.dark ? "Dark Mode" : "Light Mode"),
                leading: Icon(themeMode == ThemeMode.dark
                    ? Icons.dark_mode
                    : Icons.light_mode),
                trailing: Switch(
                  value: themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    ref.read(themeModeProvider.notifier).state =
                        value ? ThemeMode.dark : ThemeMode.light;
                  },
                ),
              ),
            ),

            // SECURITY
            const SizedBox(height: 24),
            _buildSectionTitle('Security'),
            if (_biometricsAvailable)
              Card(
                child: ListTile(
                  title: const Text("Biometric Authentication"),
                  subtitle: const Text("Use fingerprint or face to unlock"),
                  leading: const Icon(Icons.fingerprint),
                  trailing: Switch(
                    value: _isBiometricEnabled,
                    onChanged: (value) async {
                      if (value) {
                        final authenticated = await _authenticateBiometric();
                        if (authenticated) {
                          await ref
                              .read(authServiceProvider)
                              .toggleBiometric(true);
                          setState(() => _isBiometricEnabled = true);
                        }
                      } else {
                        await ref
                            .read(authServiceProvider)
                            .toggleBiometric(false);
                        setState(() => _isBiometricEnabled = false);
                      }
                    },
                  ),
                ),
              ),

            // NOTIFICATIONS
            const SizedBox(height: 24),
            _buildSectionTitle('Notifications'),
            Card(
              child: ListTile(
                title: const Text("Debt Reminders"),
                subtitle: const Text("Get notified about upcoming debts"),
                leading: const Icon(Icons.notifications_active),
                trailing: Switch(
                  value: _debtRemindersEnabled,
                  onChanged: (value) async {
                    setState(() => _debtRemindersEnabled = value);

                    if (value && userId != null) {
                      await _notificationService
                          .scheduleAllDebtReminders(userId);
                      if (!mounted) return;
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Debt reminders enabled')),
                        );
                      }
                    } else if (!value && userId != null) {
                      if (!mounted) return;
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Debt reminders disabled')),
                        );
                      }
                    }
                  },
                ),
              ),
            ),

            // DATA & BACKUP
            const SizedBox(height: 24),
            _buildSectionTitle('Data & Backup'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text("Backup to Cloud"),
                    subtitle: _lastBackup != null
                        ? Text('Last backup: ${_formatDate(_lastBackup!)}')
                        : const Text('Never backed up'),
                    leading: const Icon(Icons.cloud_upload),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _backupData(),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text("Restore from Cloud"),
                    subtitle: const Text("Restore your data from cloud backup"),
                    leading: const Icon(Icons.cloud_download),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _restoreData(),
                  ),
                ],
              ),
            ),

            // EXPORT
            const SizedBox(height: 24),
            _buildSectionTitle('Export Data'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text("Export to Excel"),
                    subtitle: const Text("Download full financial report"),
                    leading: const Icon(Icons.table_chart),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _exportToExcel(),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text("Export Transactions"),
                    subtitle: const Text("Export transaction history"),
                    leading: const Icon(Icons.receipt_long),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _exportTransactions(),
                  ),
                ],
              ),
            ),

            // ABOUT & HELP
            const SizedBox(height: 24),
            _buildSectionTitle('About & Help'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text("About PennyWise"),
                    subtitle: const Text("App information"),
                    leading: const Icon(Icons.info_outline),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => _showAboutDialog(),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text("User Guide"),
                    subtitle: const Text("Learn how to use PennyWise"),
                    leading: const Icon(Icons.help_outline),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const UserGuidePage()),
                      );
                    },
                  ),
                ],
              ),
            ),

            // LOGOUT
            const SizedBox(height: 24),
            Card(
              color: Colors.red.shade50,
              child: ListTile(
                title: const Text("Log Out",
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold)),
                leading: const Icon(Icons.logout, color: Colors.red),
                onTap: () => _logout(),
              ),
            ),

            // FOOTER
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),
            const Center(
              child: Column(
                children: [
                  Text("Built by Elhusayn",
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Text("© 2025 Elhusayn. All rights reserved.",
                      style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
      ),
    );
  }

  Future<bool> _authenticateBiometric() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to enable biometric login',
        options: const AuthenticationOptions(biometricOnly: true),
      );
    } catch (e) {
      return false;
    }
  }

  Future<void> _backupData() async {
    try {
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()));

      await _backupService.autoSync();
      _lastBackup = await _backupService.getLastBackupTime();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data backed up successfully!')),
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e')),
        );
      }
    }
  }

  Future<void> _restoreData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Restore Data'),
        content: const Text(
            'This will replace your current data with cloud backup. Continue?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Restore')),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        if (!mounted) return;
        showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()));

        await _backupService.restoreAllData();

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data restored successfully!')),
          );
          // Refresh all providers
          ref.read(transactionsProvider.notifier).refresh();
          ref.read(debtsProvider.notifier).refresh();
          ref.read(budgetsProvider.notifier).loadBudgets();
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Restore failed: $e')),
          );
        }
      }
    }
  }

  Future<void> _exportToExcel() async {
    try {
      final userId = ref.read(authServiceProvider).currentUser?.uid;
      if (userId == null) return;

      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()));

      final filePath = await _exportService.exportFullReport(userId);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported to: $filePath')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _exportTransactions() async {
    try {
      final userId = ref.read(authServiceProvider).currentUser?.uid;
      if (userId == null) return;

      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()));

      final filePath = await _exportService.exportTransactionsToExcel(userId);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported to: $filePath')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("About PennyWise"),
        content: const Text(
          "Your smart personal finance companion for better money management.\n\n"
          "PennyWise helps you:\n"
          "• Track income and expenses effortlessly\n"
          "• Manage budgets and stay on target\n"
          "• Monitor debts and get timely reminders\n"
          "• Export detailed financial reports\n"
          "• Secure your data with cloud backup\n"
          "• Protect your privacy with biometric authentication\n\n"
          "Take control of your finances and build better money habits with PennyWise.\n\n"
          "Developed with ❤️ by Elhusayn",
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close")),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Log Out"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Log Out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(authServiceProvider).signOut();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, AppRouter.welcome, (route) => false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
