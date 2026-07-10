import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/presentation/providers/goal_form_view_model.dart';

class GoalFormScreen extends ConsumerStatefulWidget {
  final Goal? existingGoal;

  const GoalFormScreen({Key? key, this.existingGoal}) : super(key: key);

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _FormColorOption {
  final String hexValue;
  final String label;
  final Color color;

  const _FormColorOption({
    required this.hexValue,
    required this.label,
    required this.color,
  });
}

class _FormIconOption {
  final String key;
  final IconData icon;
  final String label;

  const _FormIconOption({
    required this.key,
    required this.icon,
    required this.label,
  });
}

class _FormFormFields {
  static const colors = [
    _FormColorOption(
      hexValue: '4279316504', // 0xFF1390D8 - Sky Blue
      label: 'Blue',
      color: Color(0xFF1390D8),
    ),
    _FormColorOption(
      hexValue: '4278568568', // 0xFF0CA678 - Emerald Green
      label: 'Green',
      color: Color(0xFF0CA678),
    ),
    _FormColorOption(
      hexValue: '4294154784', // 0xFFFD7E14 - Orange
      label: 'Orange',
      color: Color(0xFFFD7E14),
    ),
    _FormColorOption(
      hexValue: '4292850993', // 0xFFF03E3E - Coral Red
      label: 'Red',
      color: Color(0xFFF03E3E),
    ),
    _FormColorOption(
      hexValue: '4288102379', // 0xFF9C27B0 - Purple
      label: 'Purple',
      color: Color(0xFF9C27B0),
    ),
    _FormColorOption(
      hexValue: '4278241477', // 0xFF009688 - Teal
      label: 'Teal',
      color: Color(0xFF009688),
    ),
  ];

  static const icons = [
    _FormIconOption(key: 'laptop', icon: Icons.laptop, label: 'Tech'),
    _FormIconOption(
      key: 'directions_car',
      icon: Icons.directions_car,
      label: 'Car',
    ),
    _FormIconOption(key: 'flight', icon: Icons.flight, label: 'Travel'),
    _FormIconOption(key: 'home', icon: Icons.home, label: 'Home'),
    _FormIconOption(key: 'school', icon: Icons.school, label: 'Education'),
    _FormIconOption(
      key: 'card_giftcard',
      icon: Icons.card_giftcard,
      label: 'Gift',
    ),
    _FormIconOption(
      key: 'sports_esports',
      icon: Icons.sports_esports,
      label: 'Gaming',
    ),
    _FormIconOption(
      key: 'savings',
      icon: Icons.savings_outlined,
      label: 'General',
    ),
  ];
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  late TextEditingController _nameController;
  late TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    final initial = widget.existingGoal;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _amountController = TextEditingController(
      text: initial?.targetAmount.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    BuildContext context,
    DateTime? current,
    Function(DateTime?) onSelected,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now.add(const Duration(days: 90)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 3650)), // 10 years
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: const Color(0xFF1390D8)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final state = ref.watch(goalFormViewModelProvider(widget.existingGoal));
    final vm = ref.read(
      goalFormViewModelProvider(widget.existingGoal).notifier,
    );

    const skyBlue = Color(0xFF1390D8);

    // Listen for completion
    ref.listen<bool>(
      goalFormViewModelProvider(widget.existingGoal).select((s) => s.success),
      (prev, success) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.existingGoal == null
                    ? 'Goal created successfully!'
                    : 'Goal updated successfully!',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFF0CA678),
            ),
          );
          Navigator.of(context).pop();
        }
      },
    );

    // Color resolution for selected value
    Color selectedColorVal = skyBlue;
    try {
      final parsed = int.tryParse(state.colorKey);
      if (parsed != null) {
        selectedColorVal = Color(parsed);
      }
    } catch (_) {}

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.existingGoal == null
              ? 'New Savings Goal'
              : 'Edit Savings Goal',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF03E3E).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFF03E3E).withOpacity(0.24),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFF03E3E),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: const TextStyle(
                              color: Color(0xFFF03E3E),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Name field
                TextField(
                  controller: _nameController,
                  onChanged: vm.updateName,
                  decoration: InputDecoration(
                    labelText: 'Goal Name',
                    hintText: 'e.g., Summer Vacation, Emergency Fund',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.label_outline),
                  ),
                ),
                const SizedBox(height: 20),

                // Amount field
                TextField(
                  controller: _amountController,
                  onChanged: vm.updateAmount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Target Amount',
                    hintText: '0.00',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.attach_money),
                  ),
                ),
                const SizedBox(height: 20),

                // Date Picker
                InkWell(
                  onTap: () =>
                      _pickDate(context, state.targetDate, vm.updateDate),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            state.targetDate != null
                                ? DateFormat(
                                    'MMMM dd, yyyy',
                                  ).format(state.targetDate!)
                                : 'Select Target Date (Optional)',
                            style: TextStyle(
                              fontSize: 15,
                              color: state.targetDate != null
                                  ? theme.textTheme.bodyLarge?.color
                                  : theme.hintColor,
                            ),
                          ),
                        ),
                        if (state.targetDate != null)
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => vm.clearDate(),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Color Picker
                Text(
                  'Goal Theme Color',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _FormFormFields.colors.map((opt) {
                    final isSelected = state.colorKey == opt.hexValue;
                    return InkWell(
                      onTap: () => vm.updateColor(opt.hexValue),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: opt.color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: isDark ? Colors.white : Colors.black87,
                                  width: 2.5,
                                )
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: opt.color.withOpacity(0.4),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: isDark ? Colors.black : Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Icon Picker
                Text(
                  'Goal Icon',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: theme.hintColor,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: _FormFormFields.icons.length,
                  itemBuilder: (ctx, idx) {
                    final opt = _FormFormFields.icons[idx];
                    final isSelected = state.iconKey == opt.key;
                    return InkWell(
                      onTap: () => vm.updateIcon(opt.key),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? selectedColorVal.withOpacity(0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? selectedColorVal
                                : theme.dividerColor.withOpacity(0.4),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              opt.icon,
                              color: isSelected
                                  ? selectedColorVal
                                  : theme.iconTheme.color?.withOpacity(0.7),
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              opt.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? selectedColorVal
                                    : theme.hintColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 36),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: state.isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: state.isSaving ? null : () => vm.save(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: selectedColorVal,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: state.isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Save Goal'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
