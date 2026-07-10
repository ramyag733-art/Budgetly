import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/app/router/router.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart'
    as domain;
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/presentation/providers/transaction_form_state.dart';
import 'package:budgetly/features/transactions/presentation/providers/transaction_form_view_model.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  final Transaction? existingTransaction;

  const TransactionFormScreen({Key? key, this.existingTransaction})
    : super(key: key);

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _notesController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = ref.read(
      transactionFormViewModelProvider(widget.existingTransaction),
    );
    _notesController.text = state.notes ?? '';
    _amountController.text = state.amountInput;
  }

  @override
  void dispose() {
    _notesController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'work':
        return Icons.work;
      case 'laptop':
        return Icons.laptop;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'monetization_on':
        return Icons.monetization_on;
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'receipt':
        return Icons.receipt;
      case 'movie':
        return Icons.movie;
      case 'medical_services':
        return Icons.medical_services;
      case 'school':
        return Icons.school;
      default:
        return Icons.more_horiz;
    }
  }

  Color _getColor(String colorString) {
    try {
      return Color(int.parse(colorString));
    } catch (_) {
      return Colors.grey;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final notifier = ref.read(
      transactionFormViewModelProvider(widget.existingTransaction).notifier,
    );
    final state = ref.read(
      transactionFormViewModelProvider(widget.existingTransaction),
    );

    final picked = await showDatePicker(
      context: context,
      initialDate: state.transactionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: const Color(0xFF0CA678)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      notifier.updateDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(
      transactionFormViewModelProvider(widget.existingTransaction),
    );
    final notifier = ref.read(
      transactionFormViewModelProvider(widget.existingTransaction).notifier,
    );
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    final emeraldGreen = const Color(0xFF0CA678);

    // Dynamic categories list matching current selected type
    final categories = categoriesAsync.maybeWhen(
      data: (list) => list.where((c) => c.type == state.type).toList(),
      orElse: () => <domain.Category>[],
    );

    // Listen to form save success state
    ref.listen<TransactionFormState>(
      transactionFormViewModelProvider(widget.existingTransaction),
      (previous, next) {
        if (next.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.existingTransaction == null
                    ? 'Transaction added successfully!'
                    : 'Transaction updated successfully!',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: emeraldGreen,
            ),
          );
          context.pop();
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

    final isEditMode = widget.existingTransaction != null;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          isEditMode ? 'Edit Transaction' : 'New Transaction',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Segmented toggle Income/Expense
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
                onSelectionChanged: (selection) {
                  notifier.updateType(selection.first);
                  notifier.updateCategory(null); // Reset category selection
                },
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: state.type == 'expense'
                      ? Colors.redAccent.withOpacity(0.2)
                      : emeraldGreen.withOpacity(0.2),
                  selectedForegroundColor: state.type == 'expense'
                      ? Colors.redAccent
                      : emeraldGreen,
                ),
              ),
              const SizedBox(height: 24),

              // Amount entry
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
                ),
                color: isDark ? Colors.grey[850] : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: '0.00',
                      prefixText: '${ref.watch(currencySymbolProvider)} ',
                      border: InputBorder.none,
                    ),
                    onChanged: notifier.updateAmount,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Category list title with Add Category inline action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Category',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final newCatId = await context.pushNamed<String>(
                        AppRoute.addCategory,
                        queryParameters: {'type': state.type},
                      );
                      if (newCatId != null && mounted) {
                        notifier.updateCategory(newCatId);
                      }
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Category'),
                    style: TextButton.styleFrom(
                      foregroundColor: emeraldGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Category scroll picker
              if (categories.isEmpty)
                Text(
                  'No categories configured. Seed categories first.',
                  style: TextStyle(color: theme.hintColor),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final isSelected = state.categoryId == cat.id;
                    final catColor = _getColor(cat.color);

                    return InkWell(
                      onTap: () => notifier.updateCategory(cat.id),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? catColor
                                : theme.dividerColor.withOpacity(0.15),
                            width: isSelected ? 2 : 1,
                          ),
                          color: isSelected
                              ? catColor.withOpacity(0.12)
                              : (isDark ? Colors.grey[850] : Colors.white),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: catColor.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? catColor.withOpacity(0.2)
                                    : theme.dividerColor.withOpacity(0.05),
                              ),
                              child: Icon(
                                _getIconData(cat.icon),
                                color: isSelected ? catColor : theme.hintColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              cat.name,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? (isDark ? Colors.white : Colors.black87)
                                    : theme.hintColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),

              // Notes & Date picker
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
                ),
                color: isDark ? Colors.grey[850] : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Date selector row
                      ListTile(
                        leading: const Icon(Icons.calendar_today_outlined),
                        title: const Text('Date'),
                        trailing: Text(
                          DateFormat(
                            'MMM dd, yyyy',
                          ).format(state.transactionDate),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: emeraldGreen,
                          ),
                        ),
                        contentPadding: EdgeInsets.zero,
                        onTap: () => _selectDate(context),
                      ),
                      Divider(color: theme.dividerColor.withOpacity(0.1)),
                      // Notes textfield
                      TextField(
                        controller: _notesController,
                        onChanged: notifier.updateNotes,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Add notes...',
                          prefixIcon: Icon(Icons.notes),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Action buttons Save/Cancel
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: theme.dividerColor),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: state.isSaving ? null : () => notifier.save(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: emeraldGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: state.isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Save',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
