import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/goals/presentation/providers/goal_contribution_view_model.dart';

class GoalContributionScreen extends ConsumerStatefulWidget {
  final String goalId;

  const GoalContributionScreen({Key? key, required this.goalId})
    : super(key: key);

  @override
  ConsumerState<GoalContributionScreen> createState() =>
      _GoalContributionScreenState();
}

class _GoalContributionScreenState
    extends ConsumerState<GoalContributionScreen> {
  late TextEditingController _amountController;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final state = ref.watch(goalContributionViewModelProvider(widget.goalId));
    final vm = ref.read(
      goalContributionViewModelProvider(widget.goalId).notifier,
    );

    const skyBlue = Color(0xFF1390D8);

    // Listen for completion
    ref.listen<bool>(
      goalContributionViewModelProvider(widget.goalId).select((s) => s.success),
      (prev, success) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Contribution logged successfully!'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Color(0xFF0CA678),
            ),
          );
          Navigator.of(context).pop();
        }
      },
    );

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Log Contribution',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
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

                // Deposit Amount field
                TextField(
                  controller: _amountController,
                  onChanged: vm.updateAmount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Contribution Amount',
                    hintText: '0.00',
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.attach_money, size: 28),
                  ),
                ),
                const SizedBox(height: 20),

                // Note/Memo field
                TextField(
                  controller: _noteController,
                  onChanged: vm.updateNote,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Notes / Remarks (Optional)',
                    hintText: 'e.g., Birthday money, July saving deposit',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.note_alt_outlined),
                  ),
                ),
                const SizedBox(height: 36),

                // Log Button
                ElevatedButton(
                  onPressed: state.isSaving ? null : () => vm.submit(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: skyBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
                      : const Text(
                          'Log Savings Deposit',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
