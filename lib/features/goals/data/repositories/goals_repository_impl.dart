import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/goals/domain/entities/goal.dart' as domain;
import 'package:budgetly/features/goals/domain/entities/goal_contribution.dart'
    as domain;
import 'package:budgetly/features/goals/domain/failures/goal_failure.dart';
import 'package:budgetly/features/goals/domain/repositories/goals_repository.dart';

class GoalsRepositoryImpl implements GoalsRepository {
  final db.AppDatabase _database;

  GoalsRepositoryImpl(this._database);

  // ─────────────────────────────────────────────────────────────────────────
  // Watch Methods
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Stream<List<domain.Goal>> watchAll(String userId) {
    return (_database.select(_database.goals)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.isDeleted.equals(false)))
        .watch()
        .map((rows) => rows.map(_mapToGoalDomain).toList());
  }

  @override
  Stream<domain.Goal?> watchById(String goalId) {
    return (_database.select(_database.goals)
          ..where((tbl) => tbl.id.equals(goalId))
          ..where((tbl) => tbl.isDeleted.equals(false)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _mapToGoalDomain(row));
  }

  @override
  Stream<List<domain.GoalContribution>> watchContributions(String goalId) {
    return (_database.select(_database.contributions)
          ..where((tbl) => tbl.goalId.equals(goalId))
          ..where((tbl) => tbl.isDeleted.equals(false)))
        .watch()
        .map((rows) => rows.map(_mapToContributionDomain).toList());
  }

  @override
  Stream<double> watchGoalProgress(String goalId) {
    final query = _database.selectOnly(_database.contributions)
      ..addColumns([_database.contributions.amount.sum()])
      ..where(_database.contributions.goalId.equals(goalId))
      ..where(_database.contributions.isDeleted.equals(false));

    return query.watch().map((rows) {
      if (rows.isEmpty) return 0.0;
      final sum = rows.first.read(_database.contributions.amount.sum());
      return sum ?? 0.0;
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Goal Mutations
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<Either<GoalFailure, void>> setGoal(domain.Goal goal) async {
    try {
      // Find if record already exists to preserve `createdAt` if not overwriting manually
      final existing = await (_database.select(
        _database.goals,
      )..where((tbl) => tbl.id.equals(goal.id))).getSingleOrNull();

      final createdTime = existing?.createdAt ?? DateTime.now();

      await _database
          .into(_database.goals)
          .insertOnConflictUpdate(
            db.GoalsCompanion(
              id: Value(goal.id),
              userId: Value(goal.userId),
              name: Value(goal.name),
              targetAmount: Value(goal.targetAmount),
              targetDate: Value(goal.targetDate),
              iconKey: Value(goal.iconKey),
              colorKey: Value(goal.colorKey),
              status: Value(goal.status),
              isDeleted: Value(goal.isDeleted),
              updatedAt: Value(goal.updatedAt),
              pendingSync: Value(goal.pendingSync),
              serverUpdatedAt: Value(goal.serverUpdatedAt),
              createdAt: Value(createdTime),
            ),
          );
      return const Right(null);
    } catch (e) {
      return Left(GoalDatabaseFailure('Failed to save goal: $e'));
    }
  }

  @override
  Future<Either<GoalFailure, void>> deleteGoal(String goalId) async {
    try {
      final now = DateTime.now();
      final affected =
          await (_database.update(
            _database.goals,
          )..where((tbl) => tbl.id.equals(goalId))).write(
            db.GoalsCompanion(
              isDeleted: const Value(true),
              deletedAt: Value(now),
              pendingSync: const Value(true),
              updatedAt: Value(now),
            ),
          );
      if (affected == 0) {
        return Left(GoalNotFoundFailure('Goal not found: $goalId'));
      }
      return const Right(null);
    } catch (e) {
      return Left(GoalDatabaseFailure('Failed to soft-delete goal: $e'));
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Contribution Mutations
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<Either<GoalFailure, void>> addContribution(
    domain.GoalContribution contribution,
  ) async {
    try {
      await _database
          .into(_database.contributions)
          .insertOnConflictUpdate(
            db.ContributionsCompanion(
              id: Value(contribution.id),
              goalId: Value(contribution.goalId),
              amount: Value(contribution.amount),
              date: Value(contribution.date),
              note: Value(contribution.note),
              isDeleted: const Value(false),
              updatedAt: Value(contribution.updatedAt),
              pendingSync: Value(contribution.pendingSync),
              serverUpdatedAt: Value(contribution.serverUpdatedAt),
              createdAt: Value(DateTime.now()),
            ),
          );
      return const Right(null);
    } catch (e) {
      return Left(GoalDatabaseFailure('Failed to add contribution: $e'));
    }
  }

  @override
  Future<Either<GoalFailure, void>> deleteContribution(
    String contributionId,
  ) async {
    try {
      final now = DateTime.now();
      final affected =
          await (_database.update(
            _database.contributions,
          )..where((tbl) => tbl.id.equals(contributionId))).write(
            db.ContributionsCompanion(
              isDeleted: const Value(true),
              deletedAt: Value(now),
              pendingSync: const Value(true),
              updatedAt: Value(now),
            ),
          );
      if (affected == 0) {
        return Left(
          GoalNotFoundFailure('Contribution not found: $contributionId'),
        );
      }
      return const Right(null);
    } catch (e) {
      return Left(
        GoalDatabaseFailure('Failed to soft-delete contribution: $e'),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Domain Mapping
  // ─────────────────────────────────────────────────────────────────────────

  domain.Goal _mapToGoalDomain(db.Goal row) {
    return domain.Goal(
      id: row.id,
      userId: row.userId,
      name: row.name,
      targetAmount: row.targetAmount,
      targetDate: row.targetDate,
      iconKey: row.iconKey,
      colorKey: row.colorKey,
      status: row.status,
      isDeleted: row.isDeleted,
      updatedAt: row.updatedAt,
      pendingSync: row.pendingSync,
      serverUpdatedAt: row.serverUpdatedAt,
    );
  }

  domain.GoalContribution _mapToContributionDomain(db.Contribution row) {
    return domain.GoalContribution(
      id: row.id,
      goalId: row.goalId,
      amount: row.amount,
      date: row.date,
      note: row.note,
      updatedAt: row.updatedAt,
      pendingSync: row.pendingSync,
      serverUpdatedAt: row.serverUpdatedAt,
    );
  }
}
