import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart';
import 'package:budgetly/features/budgets/presentation/providers/budget_form_view_model.dart';
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart'
    as cat_domain;
import 'package:intl/intl.dart';

class BudgetFormScreen extends ConsumerStatefulWidget {
  final Budget? existingBudget;

  const BudgetFormScreen({Key? key, this.existingBudget}) : super(key: key);

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    final initialAmount = widget.existingBudget?.amount.toString() ?? '';
    _amountController = TextEditingController(text: initialAmount);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const emeraldGreen = Color(0xFF0CA678);

    // Watch form state
    final formState = ref.watch(
      budgetFormViewModelProvider(widget.existingBudget),
    );
    final formNotifier = ref.read(
      budgetFormViewModelProvider(widget.existingBudget).notifier,
    );

    // Watch visible categories for selector
    final categoriesAsync = ref.watch(visibleCategoriesStreamProvider);
    final categories = categoriesAsync.maybeWhen<List<cat_domain.Category>>(
      data: (list) => list.where((c) => c.type == 'expense').toList(),
      orElse: () => const [],
    );

    // Listen to success
    ref.listen<bool>(
      budgetFormViewModelProvider(
        widget.existingBudget,
      ).select((s) => s.success),
      (prev, success) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.existingBudget == null
                    ? 'Budget created successfully!'
                    : 'Budget updated successfully!',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: emeraldGreen,
            ),
          );
          context.pop(); // Pop back
        }
      },
    );

    // Listen to error message
    ref.listen<String?>(
      budgetFormViewModelProvider(
        widget.existingBudget,
      ).select((s) => s.errorMessage),
      (prev, err) {
        if (err != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(err),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFFE03131),
            ),
          );
        }
      },
    );

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.existingBudget == null ? 'Set Budget' : 'Edit Budget',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Card(
            elevation: 0,
            color: isDark ? Colors.grey[850] : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Amount Field
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Budget Limit Amount',
                        labelStyle: const TextStyle(fontSize: 14),
                        prefixText: '\$ ',
                        prefixStyle: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                      ),
                      onChanged: formNotifier.updateAmount,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a budget amount';
                        }
                        final parsed = double.tryParse(value);
                        if (parsed == null || parsed <= 0) {
                          return 'Please enter a valid amount greater than zero';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Category Selector
                    DropdownButtonFormField<String?>(
                      value: formState.categoryId,
                      decoration: InputDecoration(
                        labelText: 'Budget Category',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Overall (No Category)'),
                        ),
                        ...categories.map((c) {
                          return DropdownMenuItem<String?>(
                            value: c.id,
                            child: Text(c.name),
                          );
                        }),
                      ],
                      onChanged: formNotifier.updateCategory,
                    ),
                    const SizedBox(height: 20),

                    // Period display
                    Row(
                      children: [
                        Expanded(
                          child: _PeriodDropdown(
                            label: 'Month',
                            value: formState.periodMonth,
                            items: List.generate(12, (index) => index + 1),
                            itemLabel: (m) =>
                                DateFormat('MMMM').format(DateTime(2026, m)),
                            onChanged: (m) {
                              if (m != null) {
                                formNotifier.updatePeriod(
                                  m,
                                  formState.periodYear,
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PeriodDropdown(
                            label: 'Year',
                            value: formState.periodYear,
                            items: List.generate(
                              10,
                              (index) => DateTime.now().year - 2 + index,
                            ),
                            itemLabel: (y) => y.toString(),
                            onChanged: (y) {
                              if (y != null) {
                                formNotifier.updatePeriod(
                                  formState.periodMonth,
                                  y,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.pop(),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: formState.isSaving
                                ? null
                                : () {
                                    if (_formKey.currentState!.validate()) {
                                      formNotifier.save();
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: emeraldGreen,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: formState.isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Save',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PeriodDropdown extends StatelessWidget {
  final String label;
  final int value;
  final List<int> items;
  final String Function(int) itemLabel;
  final ValueChanged<int?> onChanged;

  const _PeriodDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      items: items.map((i) {
        return DropdownMenuItem<int>(value: i, child: Text(itemLabel(i)));
      }).toList(),
      onChanged: onChanged,
    );
  }
}
