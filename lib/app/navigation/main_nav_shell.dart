import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/l10n/app_localizations.dart';

/// Scaffold that hosts the bottom navigation bar and renders the active
/// [StatefulShellRoute] branch in its body.
///
/// Each branch corresponds to one top-level tab:
///   0 → Home / Dashboard  (/home)
///   1 → Transactions       (/transactions)
///   2 → Budgets & Goals    (/budgets)
///   3 → Analytics          (/analytics)
///   4 → Settings           (/settings)
class MainNavShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavShell({Key? key, required this.navigationShell})
    : super(key: key);

  static const _tabs = [
    _NavTab(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
    _NavTab(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long,
      label: 'Transactions',
    ),
    _NavTab(
      icon: Icons.savings_outlined,
      activeIcon: Icons.savings,
      label: 'Budgets',
    ),
    _NavTab(
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart,
      label: 'Analytics',
    ),
    _NavTab(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const emeraldGreen = Color(0xFF0CA678);
    final l10n = AppLocalizations.of(context);

    final tabs = [
      _NavTab(
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: l10n?.dashboardTitle ?? 'Home',
      ),
      _NavTab(
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long,
        label: l10n?.transactionsTitle ?? 'Transactions',
      ),
      _NavTab(
        icon: Icons.savings_outlined,
        activeIcon: Icons.savings,
        label: l10n?.budgetsTitle ?? 'Budgets',
      ),
      _NavTab(
        icon: Icons.bar_chart_outlined,
        activeIcon: Icons.bar_chart,
        label: l10n?.analyticsTitle ?? 'Analytics',
      ),
      _NavTab(
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        label: l10n?.settingsTitle ?? 'Settings',
      ),
    ];

    return Scaffold(
      // Each branch renders its own full Scaffold; we only provide the
      // outer shell with the bottom navigation bar.
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTabSelected,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        indicatorColor: emeraldGreen.withOpacity(0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
        destinations: tabs.map((tab) {
          return NavigationDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.activeIcon, color: emeraldGreen),
            label: tab.label,
          );
        }).toList(),
      ),
    );
  }

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      // Re-select the same branch navigates back to its root route.
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _NavTab {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
