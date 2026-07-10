import 'package:equatable/equatable.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';

class CategoryListState extends Equatable {
  final bool isLoading;
  final List<Category> categories;
  final String searchQuery;
  final String? errorMessage;
  final Category? lastDeleted; // for undo-delete support

  const CategoryListState({
    required this.isLoading,
    required this.categories,
    required this.searchQuery,
    this.errorMessage,
    this.lastDeleted,
  });

  factory CategoryListState.initial() {
    return const CategoryListState(
      isLoading: true,
      categories: [],
      searchQuery: '',
      errorMessage: null,
      lastDeleted: null,
    );
  }

  CategoryListState copyWith({
    bool? isLoading,
    List<Category>? categories,
    String? searchQuery,
    String? errorMessage,
    // Use a sentinel to allow clearing optional fields to null
    bool clearError = false,
    bool clearLastDeleted = false,
    Category? lastDeleted,
  }) {
    return CategoryListState(
      isLoading: isLoading ?? this.isLoading,
      categories: categories ?? this.categories,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      lastDeleted: clearLastDeleted ? null : lastDeleted ?? this.lastDeleted,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    categories,
    searchQuery,
    errorMessage,
    lastDeleted,
  ];
}
