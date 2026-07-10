import '../entities/category.dart';
import '../repositories/categories_repository.dart';

class WatchCategories {
  final CategoriesRepository _repository;
  const WatchCategories(this._repository);

  Stream<List<Category>> call(String userId) {
    if (userId.trim().isEmpty) {
      return Stream.value([]);
    }
    return _repository.watchAll(userId);
  }
}
