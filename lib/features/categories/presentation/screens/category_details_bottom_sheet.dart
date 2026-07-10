import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/presentation/providers/category_list_view_model.dart';
import 'package:budgetly/features/categories/presentation/widgets/category_constants.dart';

/// Bottom sheet that shows the details of a [Category] and provides
/// quick-action buttons for edit, hide/unhide, and delete.
class CategoryDetailsBottomSheet extends ConsumerWidget {
  final Category category;
  final VoidCallback onEdit;

  const CategoryDetailsBottomSheet({
    Key? key,
    required this.category,
    required this.onEdit,
  }) : super(key: key);

  static void show(
    BuildContext context,
    Category category, {
    required VoidCallback onEdit,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ProviderScope(
        parent: ProviderScope.containerOf(context),
        child: CategoryDetailsBottomSheet(category: category, onEdit: onEdit),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = categoryColor(category.color);
    final vm = ref.read(categoryListViewModelProvider.notifier);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Hero row ──────────────────────────────────────────────────────
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.14),
                child: Icon(
                  categoryIconData(category.icon),
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _TypeChip(type: category.type, color: color),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          Divider(color: theme.dividerColor.withOpacity(0.1)),
          const SizedBox(height: 8),

          // ── Detail rows ───────────────────────────────────────────────────
          _DetailRow(
            icon: Icons.label_outline,
            label: 'Type',
            value: category.type == 'income' ? 'Income' : 'Expense',
          ),
          if (category.isDefault)
            _DetailRow(
              icon: Icons.star_outline,
              label: 'Default',
              value: 'System default category',
            ),
          _DetailRow(
            icon: category.isHidden
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            label: 'Visibility',
            value: category.isHidden ? 'Hidden' : 'Visible',
          ),
          _DetailRow(
            icon: category.pendingSync
                ? Icons.cloud_off_outlined
                : Icons.cloud_done_outlined,
            label: 'Sync',
            value: category.pendingSync ? 'Pending sync' : 'Synced',
          ),

          const SizedBox(height: 20),

          // ── Action buttons ────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: Icon(
                    category.isHidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                  ),
                  label: Text(category.isHidden ? 'Unhide' : 'Hide'),
                  onPressed: () async {
                    Navigator.of(context).pop();
                    if (category.isHidden) {
                      await vm.unhideCategory(category.id);
                    } else {
                      await vm.hideCategory(category.id);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    onEdit();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(
                Icons.delete_outline,
                size: 18,
                color: Colors.red,
              ),
              label: const Text('Delete', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await vm.deleteCategory(category);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  final String type;
  final Color color;
  const _TypeChip({required this.type, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        type == 'income' ? 'Income' : 'Expense',
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.hintColor),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: TextStyle(fontSize: 13, color: theme.hintColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
