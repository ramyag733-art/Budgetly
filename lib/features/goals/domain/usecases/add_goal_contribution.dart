import 'package:dartz/dartz.dart';
import '../entities/goal_contribution.dart';
import '../failures/goal_failure.dart';
import '../repositories/goals_repository.dart';
import 'update_goal_progress.dart';

/// Logs a manual contribution to a savings goal, and runs a status check update.
class AddGoalContribution {
  final GoalsRepository _repository;
  final UpdateGoalProgress _updateGoalProgress;

  const AddGoalContribution(this._repository, this._updateGoalProgress);

  Future<Either<GoalFailure, void>> call(GoalContribution contribution) async {
    if (contribution.goalId.trim().isEmpty) {
      return const Left(GoalValidationFailure('Goal id cannot be empty.'));
    }
    if (contribution.amount <= 0) {
      return const Left(
        GoalValidationFailure('Contribution amount must be greater than zero.'),
      );
    }

    final result = await _repository.addContribution(contribution);
    return result.fold(
      (failure) => Left(failure),
      (_) => _updateGoalProgress(contribution.goalId),
    );
  }
}
