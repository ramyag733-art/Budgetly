import 'package:dartz/dartz.dart';
import '../entities/goal.dart';
import '../failures/goal_failure.dart';
import '../repositories/goals_repository.dart';

class UpdateGoal {
  final GoalsRepository _repository;
  const UpdateGoal(this._repository);

  Future<Either<GoalFailure, void>> call(Goal goal) async {
    if (goal.id.trim().isEmpty) {
      return const Left(GoalValidationFailure('Goal id cannot be empty.'));
    }
    if (goal.name.trim().isEmpty) {
      return const Left(GoalValidationFailure('Goal name cannot be empty.'));
    }
    if (goal.targetAmount <= 0) {
      return const Left(
        GoalValidationFailure('Target amount must be greater than zero.'),
      );
    }
    return _repository.setGoal(goal);
  }
}
