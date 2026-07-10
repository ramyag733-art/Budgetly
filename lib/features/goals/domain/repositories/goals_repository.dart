import 'package:dartz/dartz.dart';
import '../entities/goal.dart';
import '../entities/goal_contribution.dart';
import '../failures/goal_failure.dart';

abstract class GoalsRepository {
  /// Watches all non-deleted goals for a user.
  Stream<List<Goal>> watchAll(String userId);

  /// Watches a single goal by its id.
  Stream<Goal?> watchById(String goalId);

  /// Watches all contributions logged for a given goal.
  Stream<List<GoalContribution>> watchContributions(String goalId);

  /// Watches the sum of all contribution amounts for a given goal.
  Stream<double> watchGoalProgress(String goalId);

  /// Upserts a goal record (insert or replace on conflict).
  Future<Either<GoalFailure, void>> setGoal(Goal goal);

  /// Soft deletes a goal (sets isDeleted = true).
  Future<Either<GoalFailure, void>> deleteGoal(String goalId);

  /// Records a contribution toward a savings goal.
  Future<Either<GoalFailure, void>> addContribution(
    GoalContribution contribution,
  );

  /// Deletes a contribution record by id.
  Future<Either<GoalFailure, void>> deleteContribution(String contributionId);
}
