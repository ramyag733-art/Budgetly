import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:budgetly/features/goals/domain/entities/goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/add_goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/delete_goal_contribution.dart';
import 'package:budgetly/features/goals/presentation/providers/goals_providers.dart';

class GoalContributionState extends Equatable {
  final String amount;
  final String note;
  final bool isSaving;
  final bool success;
  final String? errorMessage;

  const GoalContributionState({
    required this.amount,
    required this.note,
    required this.isSaving,
    required this.success,
    this.errorMessage,
  });

  factory GoalContributionState.initial() {
    return const GoalContributionState(
      amount: '',
      note: '',
      isSaving: false,
      success: false,
      errorMessage: null,
    );
  }

  GoalContributionState copyWith({
    String? amount,
    String? note,
    bool? isSaving,
    bool? success,
    String? errorMessage,
    bool clearError = false,
  }) {
    return GoalContributionState(
      amount: amount ?? this.amount,
      note: note ?? this.note,
      isSaving: isSaving ?? this.isSaving,
      success: success ?? this.success,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [amount, note, isSaving, success, errorMessage];
}

class GoalContributionViewModel extends StateNotifier<GoalContributionState> {
  final String _goalId;
  final AddGoalContribution _addContribution;
  final DeleteGoalContribution _deleteContribution;
  final Uuid _uuid = const Uuid();

  GoalContributionViewModel({
    required String goalId,
    required AddGoalContribution addContribution,
    required DeleteGoalContribution deleteContribution,
  }) : _goalId = goalId,
       _addContribution = addContribution,
       _deleteContribution = deleteContribution,
       super(GoalContributionState.initial());

  void updateAmount(String value) => state = state.copyWith(amount: value);
  void updateNote(String value) => state = state.copyWith(note: value);

  Future<void> submit() async {
    state = state.copyWith(isSaving: true, clearError: true, success: false);

    final double? parsedAmount = double.tryParse(state.amount);
    if (parsedAmount == null || parsedAmount <= 0) {
      state = state.copyWith(
        errorMessage:
            'Please enter a valid contribution amount greater than zero.',
        isSaving: false,
      );
      return;
    }

    final contribution = GoalContribution(
      id: _uuid.v4(),
      goalId: _goalId,
      amount: parsedAmount,
      date: DateTime.now(),
      note: state.note.trim().isNotEmpty ? state.note.trim() : null,
      updatedAt: DateTime.now(),
      pendingSync: true,
    );

    final result = await _addContribution(contribution);
    result.fold(
      (failure) => state = state.copyWith(
        errorMessage: failure.message,
        isSaving: false,
      ),
      (_) {
        state = state.copyWith(
          isSaving: false,
          success: true,
          amount: '',
          note: '',
        );
      },
    );
  }

  Future<void> removeContribution(String id) async {
    state = state.copyWith(isSaving: true, clearError: true);
    final result = await _deleteContribution(
      contributionId: id,
      goalId: _goalId,
    );
    result.fold(
      (failure) => state = state.copyWith(
        errorMessage: failure.message,
        isSaving: false,
      ),
      (_) => state = state.copyWith(isSaving: false),
    );
  }
}

final goalContributionViewModelProvider = StateNotifierProvider.autoDispose
    .family<GoalContributionViewModel, GoalContributionState, String>((
      ref,
      goalId,
    ) {
      return GoalContributionViewModel(
        goalId: goalId,
        addContribution: ref.watch(addGoalContributionProvider),
        deleteContribution: ref.watch(deleteGoalContributionProvider),
      );
    });
