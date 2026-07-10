import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_use_cases.dart';

/// Placeholder Settings screen.
///
/// Provides real logout / guest-upgrade actions already available from the
/// auth layer; all other settings (theme, currency, profile) will be
/// implemented in Phase 1.9.
class SettingsPlaceholderScreen extends ConsumerWidget {
  const SettingsPlaceholderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = ref.watch(authStateProvider);

    final isGuest =
        authState is AuthAuthenticated &&
        (authState as AuthAuthenticated).user.isAnonymous;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      body: ListView(
        children: [
          // ── Account section ──────────────────────────────────────────────
          _SectionHeader(label: 'Account'),
          if (isGuest)
            _SettingsTile(
              icon: Icons.person_add_outlined,
              iconColor: const Color(0xFF0CA678),
              title: 'Create Account',
              subtitle: 'Save your data to the cloud',
              onTap: () {}, // Will be wired in Phase 1.9
            ),
          _SettingsTile(
            icon: Icons.logout_outlined,
            iconColor: Colors.red,
            title: 'Sign Out',
            subtitle: isGuest ? 'Exit guest mode' : 'Sign out of your account',
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sign Out'),
                  content: const Text('Are you sure you want to sign out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text(
                        'Sign Out',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(authUseCasesProvider).signOut();
              }
            },
          ),

          // ── Coming Soon section ─────────────────────────────────────────
          _SectionHeader(label: 'Coming Soon'),
          _SettingsTile(
            icon: Icons.palette_outlined,
            iconColor: const Color(0xFF7950F2),
            title: 'Theme',
            subtitle: 'System default',
            onTap: null, // Phase 1.9
            trailing: _ComingSoonBadge(),
          ),
          _SettingsTile(
            icon: Icons.currency_exchange_outlined,
            iconColor: const Color(0xFF1390D8),
            title: 'Currency',
            subtitle: 'USD — US Dollar',
            onTap: null, // Phase 1.9
            trailing: _ComingSoonBadge(),
          ),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            iconColor: const Color(0xFFF08C00),
            title: 'Notifications',
            subtitle: 'Budget alerts & reminders',
            onTap: null, // Phase 1.9
            trailing: _ComingSoonBadge(),
          ),
          _SettingsTile(
            icon: Icons.download_outlined,
            iconColor: const Color(0xFF0CA678),
            title: 'Export Data',
            subtitle: 'Download CSV',
            onTap: null, // Phase 1.9
            trailing: _ComingSoonBadge(),
          ),

          // ── About section ────────────────────────────────────────────────
          _SectionHeader(label: 'About'),
          _SettingsTile(
            icon: Icons.info_outline,
            iconColor: theme.hintColor,
            title: 'Version',
            subtitle: '1.0.0 (build 1)',
            onTap: null,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: theme.hintColor,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Card(
        elevation: 0,
        color: isDark ? Colors.grey[850] : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: theme.hintColor),
          ),
          trailing:
              trailing ??
              (onTap != null ? const Icon(Icons.chevron_right) : null),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _ComingSoonBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Soon',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.orange,
        ),
      ),
    );
  }
}
