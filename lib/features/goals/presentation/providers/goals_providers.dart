import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/core/di/di.dart';
import 'package:budgetly/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:budgetly/features/goals/domain/repositories/goals_repository.dart';
import 'package:budgetly/features/goals/domain/entities/goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/add_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/add_goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/delete_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/delete_goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/update_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/update_goal_progress.dart';
import 'package:budgetly/features/goals/domain/usecases/watch_goals.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Repository Provider
// ─────────────────────────────────────────────────────────────────────────────

final goalsRepositoryProvider = Provider<GoalsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return GoalsRepositoryImpl(db);
});

// ─────────────────────────────────────────────────────────────────────────────
// Use Case Providers
// ─────────────────────────────────────────────────────────────────────────────

final addGoalProvider = Provider<AddGoal>((ref) {
  final repo = ref.watch(goalsRepositoryProvider);
  return AddGoal(repo);
});

final updateGoalProvider = Provider<UpdateGoal>((ref) {
  final repo = ref.watch(goalsRepositoryProvider);
  return UpdateGoal(repo);
});

final deleteGoalProvider = Provider<DeleteGoal>((ref) {
  final repo = ref.watch(goalsRepositoryProvider);
  return DeleteGoal(repo);
});

final watchGoalsProvider = Provider<WatchGoals>((ref) {
  final repo = ref.watch(goalsRepositoryProvider);
  return WatchGoals(repo);
});

final updateGoalProgressProvider = Provider<UpdateGoalProgress>((ref) {
  final repo = ref.watch(goalsRepositoryProvider);
  return UpdateGoalProgress(repo);
});

final addGoalContributionProvider = Provider<AddGoalContribution>((ref) {
  final repo = ref.watch(goalsRepositoryProvider);
  final progress = ref.watch(updateGoalProgressProvider);
  return AddGoalContribution(repo, progress);
});

final deleteGoalContributionProvider = Provider<DeleteGoalContribution>((ref) {
  final repo = ref.watch(goalsRepositoryProvider);
  final progress = ref.watch(updateGoalProgressProvider);
  return DeleteGoalContribution(repo, progress);
});

final goalProgressProvider = StreamProvider.family<double, String>((
  ref,
  goalId,
) {
  return ref.watch(goalsRepositoryProvider).watchGoalProgress(goalId);
});

final goalContributionsProvider =
    StreamProvider.family<List<GoalContribution>, String>((ref, goalId) {
      return ref.watch(goalsRepositoryProvider).watchContributions(goalId);
    });
