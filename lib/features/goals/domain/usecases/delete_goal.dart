import 'package:dartz/dartz.dart';
import '../failures/goal_failure.dart';
import '../repositories/goals_repository.dart';

class DeleteGoal {
  final GoalsRepository _repository;
  const DeleteGoal(this._repository);

  Future<Either<GoalFailure, void>> call(String goalId) async {
    if (goalId.trim().isEmpty) {
      return const Left(GoalValidationFailure('Goal id cannot be empty.'));
    }
    return _repository.deleteGoal(goalId);
  }
}
