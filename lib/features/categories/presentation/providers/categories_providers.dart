import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/core/di/di.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/domain/repositories/categories_repository.dart';
import 'package:budgetly/features/categories/domain/usecases/add_category.dart';
import 'package:budgetly/features/categories/domain/usecases/update_category.dart';
import 'package:budgetly/features/categories/domain/usecases/delete_category.dart';
import 'package:budgetly/features/categories/domain/usecases/watch_categories.dart';
import 'package:budgetly/features/categories/domain/usecases/search_categories.dart';

// ─── Repository ──────────────────────────────────────────────────────────────

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return CategoriesRepositoryImpl(db);
});

// ─── Streams ─────────────────────────────────────────────────────────────────

/// All non-deleted categories (includes hidden) for the current user.
final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    loading: () => const Stream.empty(),
    authenticated: (user) =>
        ref.watch(categoriesRepositoryProvider).watchAll(user.uid),
    unauthenticated: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

/// Only non-deleted, non-hidden categories for UI pickers.
final visibleCategoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    loading: () => const Stream.empty(),
    authenticated: (user) =>
        ref.watch(categoriesRepositoryProvider).watchVisible(user.uid),
    unauthenticated: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ─── Use Cases ────────────────────────────────────────────────────────────────

final addCategoryProvider = Provider<AddCategory>((ref) {
  final repo = ref.watch(categoriesRepositoryProvider);
  return AddCategory(repo);
});

final updateCategoryProvider = Provider<UpdateCategory>((ref) {
  final repo = ref.watch(categoriesRepositoryProvider);
  return UpdateCategory(repo);
});

final deleteCategoryProvider = Provider<DeleteCategory>((ref) {
  final repo = ref.watch(categoriesRepositoryProvider);
  return DeleteCategory(repo);
});

final watchCategoriesProvider = Provider<WatchCategories>((ref) {
  final repo = ref.watch(categoriesRepositoryProvider);
  return WatchCategories(repo);
});

final searchCategoriesProvider = Provider<SearchCategories>((ref) {
  return const SearchCategories();
});

/// Convenience: hides a default category (sets isHidden = true).
final hideCategoryProvider = Provider<Future<void> Function(String)>((ref) {
  final repo = ref.watch(categoriesRepositoryProvider);
  return (String id) async {
    await repo.hideCategory(id);
  };
});

/// Convenience: restores a hidden category (sets isHidden = false).
final unhideCategoryProvider = Provider<Future<void> Function(String)>((ref) {
  final repo = ref.watch(categoriesRepositoryProvider);
  return (String id) async {
    await repo.unhideCategory(id);
  };
});
