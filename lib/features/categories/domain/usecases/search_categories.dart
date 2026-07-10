import '../entities/category.dart';

class SearchCategories {
  const SearchCategories();

  List<Category> call(List<Category> categories, String query) {
    if (query.trim().isEmpty) {
      return categories;
    }
    final lowercaseQuery = query.trim().toLowerCase();
    return categories
        .where((cat) => cat.name.toLowerCase().contains(lowercaseQuery))
        .toList();
  }
}
