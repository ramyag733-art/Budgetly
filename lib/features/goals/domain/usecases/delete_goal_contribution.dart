import 'package:dartz/dartz.dart';
import '../failures/goal_failure.dart';
import '../repositories/goals_repository.dart';
import 'update_goal_progress.dart';

/// Deletes a contribution record, and runs a status check update on its parent goal.
class DeleteGoalContribution {
  final GoalsRepository _repository;
  final UpdateGoalProgress _updateGoalProgress;

  const DeleteGoalContribution(this._repository, this._updateGoalProgress);

  Future<Either<GoalFailure, void>> call({
    required String contributionId,
    required String goalId,
  }) async {
    if (contributionId.trim().isEmpty) {
      return const Left(
        GoalValidationFailure('Contribution id cannot be empty.'),
      );
    }
    if (goalId.trim().isEmpty) {
      return const Left(GoalValidationFailure('Goal id cannot be empty.'));
    }

    final result = await _repository.deleteContribution(contributionId);
    return result.fold(
      (failure) => Left(failure),
      (_) => _updateGoalProgress(goalId),
    );
  }
}
