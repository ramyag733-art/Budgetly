import 'package:dartz/dartz.dart';
import '../entities/goal.dart';
import '../failures/goal_failure.dart';
import '../repositories/goals_repository.dart';

class AddGoal {
  final GoalsRepository _repository;
  const AddGoal(this._repository);

  Future<Either<GoalFailure, void>> call(Goal goal) async {
    if (goal.userId.trim().isEmpty) {
      return const Left(GoalValidationFailure('User is not authenticated.'));
    }
    if (goal.name.trim().isEmpty) {
      return const Left(GoalValidationFailure('Goal name cannot be empty.'));
    }
    if (goal.targetAmount <= 0) {
      return const Left(
        GoalValidationFailure('Target amount must be greater than zero.'),
      );
    }
    if (goal.iconKey.trim().isEmpty) {
      return const Left(GoalValidationFailure('Goal icon cannot be empty.'));
    }
    if (goal.colorKey.trim().isEmpty) {
      return const Left(GoalValidationFailure('Goal color cannot be empty.'));
    }
    return _repository.setGoal(goal);
  }
}
