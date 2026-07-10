import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/categories/domain/entities/category.dart'
    as domain;
import 'package:budgetly/features/categories/domain/failures/category_failure.dart';
import 'package:budgetly/features/categories/domain/repositories/categories_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  final db.AppDatabase _database;
  final Uuid _uuid = const Uuid();

  CategoriesRepositoryImpl(this._database);

  @override
  Stream<List<domain.Category>> watchAll(String userId) {
    return (_database.select(_database.categories)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.isDeleted.equals(false)))
        .watch()
        .map((rows) => rows.map(_mapToDomain).toList());
  }

  @override
  Stream<List<domain.Category>> watchVisible(String userId) {
    return (_database.select(_database.categories)
          ..where((tbl) => tbl.userId.equals(userId))
          ..where((tbl) => tbl.isDeleted.equals(false))
          ..where((tbl) => tbl.isHidden.equals(false)))
        .watch()
        .map((rows) => rows.map(_mapToDomain).toList());
  }

  @override
  Future<Either<CategoryFailure, void>> add(domain.Category category) async {
    try {
      await _database
          .into(_database.categories)
          .insertOnConflictUpdate(
            db.CategoriesCompanion(
              id: Value(category.id),
              userId: Value(category.userId),
              name: Value(category.name),
              type: Value(category.type),
              icon: Value(category.icon),
              color: Value(category.color),
              isDefault: Value(category.isDefault),
              isHidden: Value(category.isHidden),
              isDeleted: Value(category.isDeleted),
              deletedAt: Value(category.deletedAt),
              updatedAt: Value(category.updatedAt),
              pendingSync: Value(category.pendingSync),
              serverUpdatedAt: Value(category.serverUpdatedAt),
            ),
          );
      return const Right(null);
    } catch (e) {
      return Left(CategoryDatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<CategoryFailure, void>> updateCategory(
    domain.Category category,
  ) async {
    try {
      await (_database.update(
        _database.categories,
      )..where((tbl) => tbl.id.equals(category.id))).write(
        db.CategoriesCompanion(
          name: Value(category.name),
          type: Value(category.type),
          icon: Value(category.icon),
          color: Value(category.color),
          isDefault: Value(category.isDefault),
          isHidden: Value(category.isHidden),
          isDeleted: Value(category.isDeleted),
          deletedAt: Value(category.deletedAt),
          updatedAt: Value(category.updatedAt),
          pendingSync: Value(category.pendingSync),
          serverUpdatedAt: Value(category.serverUpdatedAt),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(CategoryDatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<CategoryFailure, void>> deleteCategory(String id) async {
    try {
      await (_database.update(
        _database.categories,
      )..where((tbl) => tbl.id.equals(id))).write(
        db.CategoriesCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          pendingSync: const Value(true),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(CategoryDatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<CategoryFailure, void>> hideCategory(String id) async {
    try {
      await (_database.update(
        _database.categories,
      )..where((tbl) => tbl.id.equals(id))).write(
        db.CategoriesCompanion(
          isHidden: const Value(true),
          updatedAt: Value(DateTime.now()),
          pendingSync: const Value(true),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(CategoryDatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<CategoryFailure, void>> unhideCategory(String id) async {
    try {
      await (_database.update(
        _database.categories,
      )..where((tbl) => tbl.id.equals(id))).write(
        db.CategoriesCompanion(
          isHidden: const Value(false),
          updatedAt: Value(DateTime.now()),
          pendingSync: const Value(true),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(CategoryDatabaseFailure(e.toString()));
    }
  }

  @override
  Future<bool> isEmpty() async {
    final results = await _database.select(_database.categories).get();
    return results.isEmpty;
  }

  @override
  Future<Either<CategoryFailure, void>> seedDefaultCategories(
    String userId,
  ) async {
    try {
      final now = DateTime.now();
      final defaults = [
        // Income categories
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Salary',
          type: 'income',
          icon: 'work',
          color: '0xFF0CA678',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Freelance',
          type: 'income',
          icon: 'laptop',
          color: '0xFF1390D8',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Gifts',
          type: 'income',
          icon: 'card_giftcard',
          color: '0xFFF59F00',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Other Income',
          type: 'income',
          icon: 'monetization_on',
          color: '0xFF37B24D',
          isDefault: true,
          updatedAt: now,
        ),
        // Expense categories
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Food',
          type: 'expense',
          icon: 'restaurant',
          color: '0xFFE03131',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Transport',
          type: 'expense',
          icon: 'directions_car',
          color: '0xFF1C7ED6',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Shopping',
          type: 'expense',
          icon: 'shopping_bag',
          color: '0xFFD6336C',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Bills',
          type: 'expense',
          icon: 'receipt',
          color: '0xFFF08C00',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Entertainment',
          type: 'expense',
          icon: 'movie',
          color: '0xFF7048E8',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Health',
          type: 'expense',
          icon: 'medical_services',
          color: '0xFF099268',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Education',
          type: 'expense',
          icon: 'school',
          color: '0xFF1098AD',
          isDefault: true,
          updatedAt: now,
        ),
        domain.Category(
          id: _uuid.v4(),
          userId: userId,
          name: 'Other',
          type: 'expense',
          icon: 'more_horiz',
          color: '0xFF495057',
          isDefault: true,
          updatedAt: now,
        ),
      ];

      await _database.batch((batch) {
        for (final cat in defaults) {
          batch.insert(
            _database.categories,
            db.CategoriesCompanion(
              id: Value(cat.id),
              userId: Value(cat.userId),
              name: Value(cat.name),
              type: Value(cat.type),
              icon: Value(cat.icon),
              color: Value(cat.color),
              isDefault: Value(cat.isDefault),
              isHidden: Value(cat.isHidden),
              isDeleted: Value(cat.isDeleted),
              deletedAt: Value(cat.deletedAt),
              updatedAt: Value(cat.updatedAt),
              pendingSync: Value(cat.pendingSync),
              serverUpdatedAt: Value(cat.serverUpdatedAt),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
      return const Right(null);
    } catch (e) {
      return Left(CategoryDatabaseFailure(e.toString()));
    }
  }

  domain.Category _mapToDomain(db.Category cat) {
    return domain.Category(
      id: cat.id,
      userId: cat.userId,
      name: cat.name,
      type: cat.type,
      icon: cat.icon,
      color: cat.color,
      isDefault: cat.isDefault,
      isHidden: cat.isHidden,
      isDeleted: cat.isDeleted,
      deletedAt: cat.deletedAt,
      updatedAt: cat.updatedAt,
      pendingSync: cat.pendingSync,
      serverUpdatedAt: cat.serverUpdatedAt,
    );
  }
}
