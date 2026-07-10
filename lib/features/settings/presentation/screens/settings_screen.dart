import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/l10n/app_localizations.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_state.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';
import 'package:budgetly/features/settings/presentation/widgets/settings_section.dart';
import 'package:budgetly/features/settings/presentation/widgets/settings_tile.dart';
import 'package:budgetly/features/settings/presentation/widgets/toggle_setting_tile.dart';
import 'package:budgetly/features/settings/presentation/widgets/theme_selector.dart';
import 'package:budgetly/features/settings/presentation/widgets/currency_selector.dart';
import 'package:budgetly/features/settings/presentation/widgets/about_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  void _showCurrencySelector(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => CurrencySelector(
        selectedCurrency: current,
        onSelected: (currency) {
          ref.read(settingsViewModelProvider.notifier).setCurrency(currency);
        },
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final jsonStr = await ref
        .read(settingsViewModelProvider.notifier)
        .exportData();
    if (jsonStr != null && context.mounted) {
      await Clipboard.setData(ClipboardData(text: jsonStr));
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Export Backup'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: const Text(
            'Your database backup JSON has been copied to your clipboard! You can paste and save it as a text file for safekeeping.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFF1390D8)),
              ),
            ),
          ],
        ),
      );
    }
  }

  void _importBackup(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import Backup'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Paste your backup JSON content below to restore your data. Warning: This will overwrite all your current data!',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 6,
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              decoration: InputDecoration(
                hintText: '{"version": 1, ...}',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              final json = controller.text.trim();
              if (json.isEmpty) return;

              final success = await ref
                  .read(settingsViewModelProvider.notifier)
                  .importData(json);

              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Backup imported successfully!'
                          : 'Failed to import backup. Please check JSON format.',
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: success
                        ? const Color(0xFF0CA678)
                        : const Color(0xFFF03E3E),
                  ),
                );
              }
            },
            child: const Text(
              'Import',
              style: TextStyle(color: Color(0xFF1390D8)),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => _ResetConfirmDialog(
        onConfirm: () async {
          await ref.read(settingsViewModelProvider.notifier).resetData();
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('All data reset successfully!'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Color(0xFF0CA678),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final state = ref.watch(settingsViewModelProvider);
    final vm = ref.read(settingsViewModelProvider.notifier);

    // Watch auth email
    final authState = ref.watch(authStateProvider);
    String userEmail = 'Guest User';
    authState.when(
      loading: () {},
      authenticated: (user) => userEmail = user.email ?? 'Authenticated User',
      unauthenticated: () {},
      error: (_, __) {},
    );

    final coralRed = const Color(0xFFF03E3E);

    // Listen to errors
    ref.listen<String?>(
      settingsViewModelProvider.select((s) => s.errorMessage),
      (prev, err) {
        if (err != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(err),
              behavior: SnackBarBehavior.floating,
              backgroundColor: coralRed,
            ),
          );
          vm.clearError();
        }
      },
    );

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.settingsTitle ?? 'Settings',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      body: SafeArea(
        child: state.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF1390D8)),
              )
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Column(
                  children: [
                    // Appearance Section
                    SettingsSection(
                      title: 'Appearance',
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 16.0, top: 12.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Theme Mode',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        ThemeSelector(
                          selectedMode: state.settings.themeMode,
                          onSelected: vm.setThemeMode,
                        ),
                      ],
                    ),

                    // Currency Section
                    SettingsSection(
                      title: 'Currency',
                      children: [
                        SettingsTile(
                          icon: Icons.monetization_on_outlined,
                          title: 'Default Currency',
                          subtitle: state.settings.currency,
                          onTap: () => _showCurrencySelector(
                            context,
                            ref,
                            state.settings.currency,
                          ),
                        ),
                      ],
                    ),

                    // Notifications Section
                    SettingsSection(
                      title: 'Notifications',
                      children: [
                        ToggleSettingTile(
                          icon: Icons.notifications_none_outlined,
                          title: 'Daily Reminders',
                          subtitle: 'Receive daily logging notifications',
                          value: state.settings.remindersEnabled,
                          onChanged: (val) => vm.setNotifications(
                            reminders: val,
                            budgetAlerts: state.settings.budgetAlertsEnabled,
                            goalReminders: state.settings.goalRemindersEnabled,
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        ToggleSettingTile(
                          icon: Icons.warning_amber_outlined,
                          title: 'Budget Alerts',
                          subtitle:
                              'Alert when spending exceeds 80% of budgets',
                          value: state.settings.budgetAlertsEnabled,
                          onChanged: (val) => vm.setNotifications(
                            reminders: state.settings.remindersEnabled,
                            budgetAlerts: val,
                            goalReminders: state.settings.goalRemindersEnabled,
                          ),
                        ),
                        const Divider(height: 1, indent: 56),
                        ToggleSettingTile(
                          icon: Icons.flag_outlined,
                          title: 'Goal Reminders',
                          subtitle: 'Notify on goal progress changes',
                          value: state.settings.goalRemindersEnabled,
                          onChanged: (val) => vm.setNotifications(
                            reminders: state.settings.remindersEnabled,
                            budgetAlerts: state.settings.budgetAlertsEnabled,
                            goalReminders: val,
                          ),
                        ),
                      ],
                    ),

                    // Data Backup Section
                    SettingsSection(
                      title: 'Data & Backup',
                      children: [
                        SettingsTile(
                          icon: Icons.cloud_upload_outlined,
                          title: 'Export Backup JSON',
                          subtitle: 'Export tables to clipboard text',
                          onTap: () => _exportBackup(context, ref),
                        ),
                        const Divider(height: 1, indent: 56),
                        SettingsTile(
                          icon: Icons.cloud_download_outlined,
                          title: 'Import Backup JSON',
                          subtitle: 'Restore database tables from backup text',
                          onTap: () => _importBackup(context, ref),
                        ),
                        const Divider(height: 1, indent: 56),
                        SettingsTile(
                          icon: Icons.delete_forever_outlined,
                          title: 'Reset Local Database',
                          subtitle: 'Wipe all transaction and category logs',
                          trailing: Icon(
                            Icons.error_outline,
                            color: coralRed.withOpacity(0.8),
                            size: 20,
                          ),
                          onTap: () => _confirmReset(context, ref),
                        ),
                      ],
                    ),

                    // Account Section
                    SettingsSection(
                      title: 'Account',
                      children: [
                        SettingsTile(
                          icon: Icons.person_outline,
                          title: 'Active User Profile',
                          subtitle: userEmail,
                          trailing: const SizedBox.shrink(),
                          onTap: () {},
                        ),
                        const Divider(height: 1, indent: 56),
                        SettingsTile(
                          icon: Icons.logout,
                          title: 'Log Out Account',
                          trailing: const Icon(
                            Icons.exit_to_app,
                            color: Colors.grey,
                            size: 20,
                          ),
                          onTap: () => vm.logout(),
                        ),
                      ],
                    ),

                    // About Card footer
                    const SizedBox(height: 16),
                    const AboutCard(),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ResetConfirmDialog extends StatefulWidget {
  final VoidCallback onConfirm;

  const _ResetConfirmDialog({Key? key, required this.onConfirm})
    : super(key: key);

  @override
  State<_ResetConfirmDialog> createState() => _ResetConfirmDialogState();
}

class _ResetConfirmDialogState extends State<_ResetConfirmDialog> {
  final _controller = TextEditingController();
  bool _isValid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset Application Data?'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Are you sure you want to delete all local transactions, budgets, goals, and categories? This action is permanent and cannot be undone.',
          ),
          const SizedBox(height: 16),
          Text(
            'Type "RESET" below to confirm:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'RESET',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onChanged: (val) {
              setState(() {
                _isValid = val == 'RESET';
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: _isValid
              ? () {
                  widget.onConfirm();
                  Navigator.pop(context);
                }
              : null,
          child: Text(
            'Reset',
            style: TextStyle(
              color: _isValid ? const Color(0xFFF03E3E) : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}
