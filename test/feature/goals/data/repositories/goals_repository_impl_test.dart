import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart' as domain;
import 'package:budgetly/features/goals/domain/entities/goal_contribution.dart'
    as domain;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late db.AppDatabase database;
  late GoalsRepositoryImpl repository;

  final testDate = DateTime(2026, 7, 6);
  final userId = 'user-123';
  final goalId = 'g-123';

  setUp(() {
    database = db.AppDatabase.memory();
    repository = GoalsRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  final testGoal = domain.Goal(
    id: goalId,
    userId: userId,
    name: 'New Computer',
    targetAmount: 1500.0,
    iconKey: 'laptop',
    colorKey: '0xFF1390D8',
    status: 'active',
    updatedAt: testDate,
    isDeleted: false,
    pendingSync: true,
  );

  final testContribution1 = domain.GoalContribution(
    id: 'c-1',
    goalId: goalId,
    amount: 500.0,
    date: testDate,
    updatedAt: testDate,
    pendingSync: true,
  );

  final testContribution2 = domain.GoalContribution(
    id: 'c-2',
    goalId: goalId,
    amount: 600.0,
    date: testDate,
    updatedAt: testDate,
    pendingSync: true,
  );

  group('GoalsRepositoryImpl Integration Tests', () {
    test('setGoal inserts and watchAll / watchById streams it', () async {
      final setResult = await repository.setGoal(testGoal);
      expect(setResult.isRight(), true);

      final goals = await repository.watchAll(userId).first;
      expect(goals.length, 1);
      expect(goals.first.id, testGoal.id);
      expect(goals.first.name, testGoal.name);

      final singleGoal = await repository.watchById(goalId).first;
      expect(singleGoal, isNotNull);
      expect(singleGoal!.id, testGoal.id);
    });

    test('deleteGoal performs soft delete and updates tables', () async {
      await repository.setGoal(testGoal);

      final deleteResult = await repository.deleteGoal(goalId);
      expect(deleteResult.isRight(), true);

      final goals = await repository.watchAll(userId).first;
      expect(goals.isEmpty, true);

      // Verify record is still in DB with soft-deleted flags
      final rawGoals = await database.select(database.goals).get();
      expect(rawGoals.length, 1);
      expect(rawGoals.first.isDeleted, true);
      expect(rawGoals.first.deletedAt, isNotNull);
      expect(rawGoals.first.pendingSync, true);
    });

    test(
      'addContribution logs entry and watchGoalProgress sums correctly',
      () async {
        await repository.setGoal(testGoal);

        await repository.addContribution(testContribution1);
        await repository.addContribution(testContribution2);

        final progressSum = await repository.watchGoalProgress(goalId).first;
        expect(progressSum, 1100.0); // 500 + 600

        final list = await repository.watchContributions(goalId).first;
        expect(list.length, 2);
      },
    );

    test('deleteContribution soft deletes contribution entry', () async {
      await repository.setGoal(testGoal);
      await repository.addContribution(testContribution1);

      final deleteResult = await repository.deleteContribution(
        testContribution1.id,
      );
      expect(deleteResult.isRight(), true);

      // watchContributions excludes deleted contributions
      final list = await repository.watchContributions(goalId).first;
      expect(list.isEmpty, true);

      // Progress sum excludes deleted contributions
      final progressSum = await repository.watchGoalProgress(goalId).first;
      expect(progressSum, 0.0);

      // Check DB directly
      final rawContributions = await database
          .select(database.contributions)
          .get();
      expect(rawContributions.length, 1);
      expect(rawContributions.first.isDeleted, true);
      expect(rawContributions.first.deletedAt, isNotNull);
    });
  });
}
