import 'package:dartz/dartz.dart';
import '../entities/category.dart';
import '../failures/category_failure.dart';
import '../repositories/categories_repository.dart';

class UpdateCategory {
  final CategoriesRepository _repository;
  const UpdateCategory(this._repository);

  Future<Either<CategoryFailure, void>> call(Category category) async {
    if (category.name.trim().isEmpty) {
      return const Left(
        CategoryValidationFailure('Category name cannot be empty.'),
      );
    }
    if (category.type != 'income' && category.type != 'expense') {
      return const Left(
        CategoryValidationFailure('Category type must be income or expense.'),
      );
    }
    if (category.icon.trim().isEmpty) {
      return const Left(
        CategoryValidationFailure('Category icon cannot be empty.'),
      );
    }
    if (category.color.trim().isEmpty) {
      return const Left(
        CategoryValidationFailure('Category color cannot be empty.'),
      );
    }
    return _repository.updateCategory(category);
  }
}
