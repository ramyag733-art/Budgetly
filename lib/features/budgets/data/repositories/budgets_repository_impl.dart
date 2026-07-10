import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/budgets/domain/entities/budget.dart'
    as domain;
import 'package:budgetly/features/budgets/domain/failures/budget_failure.dart';
import 'package:budgetly/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';

class BudgetsRepositoryImpl implements BudgetsRepository {
  final db.AppDatabase _database;

  BudgetsRepositoryImpl(this._database);

  // ─────────────────────────────────────────────────────────────────────────
  // Watch streams
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Stream<List<domain.Budget>> watchAll(String userId, int month, int year) {
    return (_database.select(_database.budgets)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.isDeleted.equals(false))
          ..where((tbl) => tbl.periodMonth.equals(month))
          ..where((tbl) => tbl.periodYear.equals(year)))
        .watch()
        .map((rows) => rows.map(_mapToDomain).toList());
  }

  @override
  Stream<domain.Budget?> watchByCategory(
    String userId,
    String? categoryId,
    int month,
    int year,
  ) {
    final query = _database.select(_database.budgets)
      ..where((tbl) => tbl.userId.equals(userId))
      ..where((tbl) => tbl.isDeleted.equals(false))
      ..where((tbl) => tbl.periodMonth.equals(month))
      ..where((tbl) => tbl.periodYear.equals(year));

    if (categoryId == null) {
      query.where((tbl) => tbl.categoryId.isNull());
    } else {
      query.where((tbl) => tbl.categoryId.equals(categoryId));
    }

    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _mapToDomain(row),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Mutations
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<Either<BudgetFailure, void>> setBudget(domain.Budget budget) async {
    try {
      await _database
          .into(_database.budgets)
          .insertOnConflictUpdate(
            db.BudgetsCompanion(
              id: Value(budget.id),
              userId: Value(budget.userId),
              categoryId: Value(budget.categoryId),
              amount: Value(budget.amount),
              periodMonth: Value(budget.periodMonth),
              periodYear: Value(budget.periodYear),
              isDeleted: Value(budget.isDeleted),
              updatedAt: Value(budget.updatedAt),
              pendingSync: Value(budget.pendingSync),
              serverUpdatedAt: Value(budget.serverUpdatedAt),
            ),
          );
      return const Right(null);
    } catch (e) {
      return Left(BudgetDatabaseFailure('Failed to save budget: $e'));
    }
  }

  @override
  Future<Either<BudgetFailure, void>> deleteBudget(String budgetId) async {
    try {
      final now = DateTime.now();
      final affected =
          await (_database.update(
            _database.budgets,
          )..where((tbl) => tbl.id.equals(budgetId))).write(
            db.BudgetsCompanion(
              isDeleted: const Value(true),
              updatedAt: Value(now),
              pendingSync: const Value(true),
            ),
          );
      if (affected == 0) {
        return Left(BudgetNotFoundFailure('Budget not found: $budgetId'));
      }
      return const Right(null);
    } catch (e) {
      return Left(BudgetDatabaseFailure('Failed to delete budget: $e'));
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Mapping
  // ─────────────────────────────────────────────────────────────────────────

  domain.Budget _mapToDomain(db.Budget budget) {
    return domain.Budget(
      id: budget.id,
      userId: budget.userId,
      categoryId: budget.categoryId,
      amount: budget.amount,
      periodMonth: budget.periodMonth,
      periodYear: budget.periodYear,
      isDeleted: budget.isDeleted,
      updatedAt: budget.updatedAt,
      pendingSync: budget.pendingSync,
      serverUpdatedAt: budget.serverUpdatedAt,
    );
  }
}
