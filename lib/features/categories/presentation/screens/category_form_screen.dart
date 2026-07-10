import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/presentation/providers/category_form_state.dart';
import 'package:budgetly/features/categories/presentation/providers/category_form_view_model.dart';
import 'package:budgetly/features/categories/presentation/widgets/category_color_picker.dart';
import 'package:budgetly/features/categories/presentation/widgets/category_constants.dart';
import 'package:budgetly/features/categories/presentation/widgets/category_icon_picker.dart';

/// Screen for creating a new category or editing an existing one.
class CategoryFormScreen extends ConsumerStatefulWidget {
  final Category? existingCategory;
  final String? initialType;

  const CategoryFormScreen({Key? key, this.existingCategory, this.initialType})
    : super(key: key);

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = ref.read(categoryFormViewModelProvider(widget.existingCategory));
    _nameController.text = s.name;

    // Set initial type if provided and creating a new category
    if (widget.existingCategory == null && widget.initialType != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(
              categoryFormViewModelProvider(widget.existingCategory).notifier,
            )
            .updateType(widget.initialType!);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final emeraldGreen = const Color(0xFF0CA678);

    final state = ref.watch(
      categoryFormViewModelProvider(widget.existingCategory),
    );
    final notifier = ref.read(
      categoryFormViewModelProvider(widget.existingCategory).notifier,
    );

    final currentColor = categoryColor(state.color);
    final isEditMode = widget.existingCategory != null;

    // Listen for save success / failure
    ref.listen<CategoryFormState>(
      categoryFormViewModelProvider(widget.existingCategory),
      (previous, next) {
        if (next.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEditMode
                    ? 'Category updated successfully!'
                    : 'Category added successfully!',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: emeraldGreen,
            ),
          );
          context.pop(next.newCategoryId);
        }
        if (next.errorMessage != null &&
            next.errorMessage != previous?.errorMessage) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.errorMessage!),
              behavior: SnackBarBehavior.floating,
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
      },
    );

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          isEditMode ? 'Edit Category' : 'New Category',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cancel',
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Preview card ─────────────────────────────────────────────
              _PreviewCard(
                name: state.name,
                icon: state.icon,
                color: state.color,
              ),
              const SizedBox(height: 28),

              // ── Type selector ────────────────────────────────────────────
              const Text(
                'Type',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'expense',
                    label: Text('Expense'),
                    icon: Icon(Icons.arrow_downward, size: 16),
                  ),
                  ButtonSegment<String>(
                    value: 'income',
                    label: Text('Income'),
                    icon: Icon(Icons.arrow_upward, size: 16),
                  ),
                ],
                selected: {state.type},
                onSelectionChanged: (s) => notifier.updateType(s.first),
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: state.type == 'expense'
                      ? theme.colorScheme.error.withOpacity(0.12)
                      : emeraldGreen.withOpacity(0.12),
                  selectedForegroundColor: state.type == 'expense'
                      ? theme.colorScheme.error
                      : emeraldGreen,
                ),
              ),
              const SizedBox(height: 24),

              // ── Name field ───────────────────────────────────────────────
              const Text(
                'Name',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              _InputCard(
                child: TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Coffee, Rent, Freelance…',
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.label_outline),
                  ),
                  onChanged: notifier.updateName,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 30,
                ),
              ),
              const SizedBox(height: 24),

              // ── Icon picker ──────────────────────────────────────────────
              const Text(
                'Icon',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              _InputCard(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: CircleAvatar(
                    backgroundColor: currentColor.withOpacity(0.12),
                    child: Icon(
                      categoryIconData(state.icon),
                      color: currentColor,
                    ),
                  ),
                  title: Text(state.icon),
                  subtitle: const Text('Tap to change'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final picked = await CategoryIconPicker.show(
                      context,
                      currentIcon: state.icon,
                    );
                    if (picked != null) notifier.updateIcon(picked);
                  },
                ),
              ),
              const SizedBox(height: 24),

              // ── Colour picker ─────────────────────────────────────────────
              const Text(
                'Colour',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              _InputCard(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: CircleAvatar(
                    backgroundColor: currentColor,
                    radius: 16,
                  ),
                  title: Text(state.color),
                  subtitle: const Text('Tap to change'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final picked = await CategoryColorPicker.show(
                      context,
                      currentColor: state.color,
                    );
                    if (picked != null) notifier.updateColor(picked);
                  },
                ),
              ),
              const SizedBox(height: 40),

              // ── Save button ──────────────────────────────────────────────
              FilledButton(
                onPressed: state.isSaving ? null : notifier.save,
                style: FilledButton.styleFrom(
                  backgroundColor: emeraldGreen,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: state.isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isEditMode ? 'Save Changes' : 'Create Category',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _PreviewCard extends StatelessWidget {
  final String name;
  final String icon;
  final String color;

  const _PreviewCard({
    required this.name,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final col = categoryColor(color);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [col.withOpacity(0.8), col],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: col.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Icon(categoryIconData(icon), color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name.isEmpty ? 'Category Name' : name,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontStyle: name.isEmpty ? FontStyle.italic : FontStyle.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  final Widget child;
  const _InputCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      elevation: 0,
      color: isDark ? Colors.grey[850] : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: child,
    );
  }
}
