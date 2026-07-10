import 'package:flutter/material.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'category_constants.dart';

/// A list tile that represents a single [Category] in the categories list.
class CategoryListTile extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onToggleHide;
  final VoidCallback onEdit;

  const CategoryListTile({
    Key? key,
    required this.category,
    required this.onTap,
    required this.onDelete,
    required this.onToggleHide,
    required this.onEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = categoryColor(category.color);

    return Semantics(
      label: '${category.name}, ${category.type} category',
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[850] : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
          ),
          child: Row(
            children: [
              // ── Icon badge ──────────────────────────────────────────────
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withOpacity(0.12),
                child: Icon(
                  categoryIconData(category.icon),
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),

              // ── Name / type / badges ────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            category.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (category.isDefault) ...[
                          const SizedBox(width: 6),
                          _Badge(label: 'Default', color: Colors.blue),
                        ],
                        if (category.isHidden) ...[
                          const SizedBox(width: 6),
                          _Badge(label: 'Hidden', color: Colors.grey),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      category.type == 'income' ? 'Income' : 'Expense',
                      style: TextStyle(
                        fontSize: 12,
                        color: category.type == 'income'
                            ? const Color(0xFF0CA678)
                            : theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Action menu ─────────────────────────────────────────────
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, size: 20, color: theme.hintColor),
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'toggle_hide',
                    child: Row(
                      children: [
                        Icon(
                          category.isHidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(category.isHidden ? 'Unhide' : 'Hide'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        SizedBox(width: 10),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                    case 'toggle_hide':
                      onToggleHide();
                    case 'delete':
                      onDelete();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
