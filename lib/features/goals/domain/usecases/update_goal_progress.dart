import 'package:dartz/dartz.dart';
import '../failures/goal_failure.dart';
import '../repositories/goals_repository.dart';

/// Recalculates total contributions for a savings goal, and updates its status
/// to 'completed' if the target amount is achieved (or reverts to 'active' if
/// contributions fall below).
class UpdateGoalProgress {
  final GoalsRepository _repository;
  const UpdateGoalProgress(this._repository);

  Future<Either<GoalFailure, void>> call(String goalId) async {
    final goal = await _repository.watchById(goalId).first;
    if (goal == null) {
      return Left(GoalNotFoundFailure('Goal not found: $goalId'));
    }

    final contributions = await _repository.watchContributions(goalId).first;
    final totalContribution = contributions.fold<double>(
      0.0,
      (sum, c) => sum + c.amount,
    );

    final isCompleted = totalContribution >= goal.targetAmount;
    final newStatus = isCompleted ? 'completed' : 'active';

    if (goal.status != newStatus) {
      final updatedGoal = goal.copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
        pendingSync: true,
      );
      return _repository.setGoal(updatedGoal);
    }

    return const Right(null);
  }
}
