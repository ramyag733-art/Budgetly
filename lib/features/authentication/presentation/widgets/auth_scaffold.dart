// lib/feature/authentication/presentation/widgets/auth_scaffold.dart

import 'package:flutter/material.dart';

/// A reusable Scaffold for all authentication related screens.
///
/// - Applies Material 3 theming automatically.
/// - Provides a responsive max width for larger screens.
/// - Handles safe area and optional background.
class AuthScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final bool showAppBar;
  final List<Widget>? actions;

  const AuthScaffold({
    Key? key,
    this.title,
    required this.body,
    this.showAppBar = false,
    this.actions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? Colors.grey[900] : Colors.grey[50];
    return Scaffold(
      backgroundColor: background,
      appBar: showAppBar
          ? AppBar(title: title != null ? Text(title!) : null, actions: actions)
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}
