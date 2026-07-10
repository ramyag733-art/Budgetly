import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/domain/usecases/add_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/update_goal.dart';
import 'package:budgetly/features/goals/presentation/providers/goals_providers.dart';
import 'goal_form_state.dart';

class GoalFormViewModel extends StateNotifier<GoalFormState> {
  final Ref _ref;
  final AddGoal _addGoal;
  final UpdateGoal _updateGoal;
  final Goal? _existingGoal;
  final Uuid _uuid = const Uuid();

  GoalFormViewModel({
    required Ref ref,
    required AddGoal addGoal,
    required UpdateGoal updateGoal,
    Goal? existingGoal,
  }) : _ref = ref,
       _addGoal = addGoal,
       _updateGoal = updateGoal,
       _existingGoal = existingGoal,
       super(
         existingGoal == null
             ? GoalFormState.initial()
             : GoalFormState(
                 name: existingGoal.name,
                 targetAmount: existingGoal.targetAmount.toString(),
                 targetDate: existingGoal.targetDate,
                 iconKey: existingGoal.iconKey,
                 colorKey: existingGoal.colorKey,
                 isSaving: false,
                 errorMessage: null,
                 success: false,
               ),
       );

  void updateName(String value) => state = state.copyWith(name: value);
  void updateAmount(String value) =>
      state = state.copyWith(targetAmount: value);
  void updateDate(DateTime? value) => state = state.copyWith(targetDate: value);
  void clearDate() => state = state.copyWith(clearTargetDate: true);
  void updateIcon(String value) => state = state.copyWith(iconKey: value);
  void updateColor(String value) => state = state.copyWith(colorKey: value);

  Future<void> save() async {
    state = state.copyWith(isSaving: true, clearError: true, success: false);

    if (state.name.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Goal name cannot be empty.',
        isSaving: false,
      );
      return;
    }

    final double? parsedAmount = double.tryParse(state.targetAmount);
    if (parsedAmount == null || parsedAmount <= 0) {
      state = state.copyWith(
        errorMessage: 'Please enter a valid target amount greater than zero.',
        isSaving: false,
      );
      return;
    }

    final authState = _ref.read(authStateProvider);
    final String? userId = authState.when(
      loading: () => null,
      authenticated: (user) => user.uid,
      unauthenticated: () => null,
      error: (_, __) => null,
    );

    if (userId == null) {
      state = state.copyWith(
        errorMessage: 'User is not authenticated.',
        isSaving: false,
      );
      return;
    }

    final now = DateTime.now();

    if (_existingGoal != null) {
      final updated = _existingGoal!.copyWith(
        name: state.name.trim(),
        targetAmount: parsedAmount,
        targetDate: state.targetDate,
        iconKey: state.iconKey,
        colorKey: state.colorKey,
        updatedAt: now,
        pendingSync: true,
      );
      final result = await _updateGoal(updated);
      result.fold(
        (failure) => state = state.copyWith(
          errorMessage: failure.message,
          isSaving: false,
        ),
        (_) => state = state.copyWith(isSaving: false, success: true),
      );
    } else {
      final newGoal = Goal(
        id: _uuid.v4(),
        userId: userId,
        name: state.name.trim(),
        targetAmount: parsedAmount,
        targetDate: state.targetDate,
        iconKey: state.iconKey,
        colorKey: state.colorKey,
        status: 'active',
        updatedAt: now,
        pendingSync: true,
      );
      final result = await _addGoal(newGoal);
      result.fold(
        (failure) => state = state.copyWith(
          errorMessage: failure.message,
          isSaving: false,
        ),
        (_) => state = state.copyWith(isSaving: false, success: true),
      );
    }
  }
}

final goalFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<GoalFormViewModel, GoalFormState, Goal?>((ref, existing) {
      return GoalFormViewModel(
        ref: ref,
        addGoal: ref.watch(addGoalProvider),
        updateGoal: ref.watch(updateGoalProvider),
        existingGoal: existing,
      );
    });
