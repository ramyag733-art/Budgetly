import 'package:flutter/material.dart';

enum SyncStatus { synced, syncing, offline, error }

class SyncIndicator extends StatefulWidget {
  final SyncStatus status;

  const SyncIndicator({Key? key, required this.status}) : super(key: key);

  @override
  State<SyncIndicator> createState() => _SyncIndicatorState();
}

class _SyncIndicatorState extends State<SyncIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _updateAnimation();
  }

  @override
  void didUpdateWidget(covariant SyncIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateAnimation();
  }

  void _updateAnimation() {
    if (widget.status == SyncStatus.syncing) {
      _rotationController.repeat();
    } else {
      _rotationController.stop();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    IconData iconData;
    Color iconColor;
    String tooltip;

    switch (widget.status) {
      case SyncStatus.synced:
        iconData = Icons.cloud_done_outlined;
        iconColor = const Color(0xFF0CA678); // emeraldGreen
        tooltip = 'All changes synced';
        break;
      case SyncStatus.syncing:
        iconData = Icons.sync;
        iconColor = const Color(0xFF1390D8); // skyBlue
        tooltip = 'Syncing changes...';
        break;
      case SyncStatus.offline:
        iconData = Icons.cloud_off_outlined;
        iconColor = Colors.grey;
        tooltip = 'Working offline';
        break;
      case SyncStatus.error:
        iconData = Icons.cloud_off;
        iconColor = const Color(0xFFE03131); // red
        tooltip = 'Sync error';
        break;
    }

    final childIcon = Icon(iconData, color: iconColor, size: 20);

    return Tooltip(
      message: tooltip,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: widget.status == SyncStatus.syncing
            ? RotationTransition(turns: _rotationController, child: childIcon)
            : childIcon,
      ),
    );
  }
}
