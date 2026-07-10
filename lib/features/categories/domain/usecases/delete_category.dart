import 'package:dartz/dartz.dart';
import '../failures/category_failure.dart';
import '../repositories/categories_repository.dart';

class DeleteCategory {
  final CategoriesRepository _repository;
  const DeleteCategory(this._repository);

  Future<Either<CategoryFailure, void>> call(String id) async {
    if (id.trim().isEmpty) {
      return const Left(
        CategoryValidationFailure('Category ID cannot be empty.'),
      );
    }
    return _repository.deleteCategory(id);
  }
}
