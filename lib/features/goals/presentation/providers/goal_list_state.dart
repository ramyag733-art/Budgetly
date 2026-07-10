import 'package:equatable/equatable.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/domain/entities/goal_contribution.dart';

class GoalListState extends Equatable {
  final bool isLoading;
  final List<Goal> goals;
  final String? errorMessage;
  final Goal? lastDeleted;
  final List<GoalContribution>? lastDeletedContributions;

  const GoalListState({
    required this.isLoading,
    required this.goals,
    this.errorMessage,
    this.lastDeleted,
    this.lastDeletedContributions,
  });

  factory GoalListState.initial() {
    return const GoalListState(
      isLoading: true,
      goals: [],
      errorMessage: null,
      lastDeleted: null,
      lastDeletedContributions: null,
    );
  }

  GoalListState copyWith({
    bool? isLoading,
    List<Goal>? goals,
    String? errorMessage,
    bool clearError = false,
    bool clearLastDeleted = false,
    Goal? lastDeleted,
    List<GoalContribution>? lastDeletedContributions,
  }) {
    return GoalListState(
      isLoading: isLoading ?? this.isLoading,
      goals: goals ?? this.goals,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      lastDeleted: clearLastDeleted ? null : lastDeleted ?? this.lastDeleted,
      lastDeletedContributions: clearLastDeleted
          ? null
          : lastDeletedContributions ?? this.lastDeletedContributions,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    goals,
    errorMessage,
    lastDeleted,
    lastDeletedContributions,
  ];
}
