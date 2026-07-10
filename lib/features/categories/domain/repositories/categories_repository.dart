import 'package:dartz/dartz.dart';
import '../entities/category.dart';
import '../failures/category_failure.dart';

abstract class CategoriesRepository {
  /// Streams all non-deleted categories (includes hidden).
  Stream<List<Category>> watchAll(String userId);

  /// Streams only non-deleted, non-hidden categories for display.
  Stream<List<Category>> watchVisible(String userId);

  Future<Either<CategoryFailure, void>> add(Category category);
  Future<Either<CategoryFailure, void>> updateCategory(Category category);
  Future<Either<CategoryFailure, void>> deleteCategory(String id);
  Future<Either<CategoryFailure, void>> hideCategory(String id);
  Future<Either<CategoryFailure, void>> unhideCategory(String id);
  Future<Either<CategoryFailure, void>> seedDefaultCategories(String userId);
  Future<bool> isEmpty();
}
