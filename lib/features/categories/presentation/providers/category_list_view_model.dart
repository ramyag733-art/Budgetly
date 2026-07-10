import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/domain/usecases/delete_category.dart';
import 'package:budgetly/features/categories/domain/usecases/search_categories.dart';
import 'package:budgetly/features/categories/domain/usecases/watch_categories.dart';
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'category_list_state.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CategoryListViewModel
// ─────────────────────────────────────────────────────────────────────────────

class CategoryListViewModel extends StateNotifier<CategoryListState> {
  final Ref _ref;
  final WatchCategories _watchCategories;
  final SearchCategories _searchCategories;
  final DeleteCategory _deleteCategory;

  StreamSubscription<List<Category>>? _categoriesSub;
  List<Category> _rawCategories = [];

  CategoryListViewModel({
    required Ref ref,
    required WatchCategories watchCategories,
    required SearchCategories searchCategories,
    required DeleteCategory deleteCategory,
  }) : _ref = ref,
       _watchCategories = watchCategories,
       _searchCategories = searchCategories,
       _deleteCategory = deleteCategory,
       super(CategoryListState.initial()) {
    _listenToAuth();
  }

  // ── Auth listener ──────────────────────────────────────────────────────────

  void _listenToAuth() {
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      next.when(
        loading: () => state = state.copyWith(isLoading: true),
        authenticated: (user) => _initForUser(user.uid),
        unauthenticated: () {
          _cancelSubscription();
          state = CategoryListState.initial();
        },
        error: (Object err, _) {
          _cancelSubscription();
          state = state.copyWith(
            isLoading: false,
            errorMessage: err.toString(),
          );
        },
      );
    }, fireImmediately: true);
  }

  // ── Data initialization ────────────────────────────────────────────────────

  void _initForUser(String userId) {
    state = state.copyWith(isLoading: true, clearError: true);
    _cancelSubscription();

    _categoriesSub = _watchCategories(userId).listen(
      (cats) {
        _rawCategories = cats;
        _applySearch();
      },
      onError: (Object err) {
        state = state.copyWith(errorMessage: err.toString(), isLoading: false);
      },
    );
  }

  // ── Search ─────────────────────────────────────────────────────────────────

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _applySearch();
  }

  void _applySearch() {
    final results = _searchCategories(_rawCategories, state.searchQuery);
    state = state.copyWith(categories: results, isLoading: false);
  }

  // ── Delete / Undo ──────────────────────────────────────────────────────────

  Future<void> deleteCategory(Category category) async {
    final result = await _deleteCategory(category.id);
    result.fold(
      (failure) => state = state.copyWith(errorMessage: failure.message),
      (_) => state = state.copyWith(lastDeleted: category),
    );
  }

  Future<void> undoDelete() async {
    final cat = state.lastDeleted;
    if (cat == null) return;
    state = state.copyWith(clearLastDeleted: true);

    // Re-add the soft-deleted category by inserting it fresh (un-deleted)
    final restored = cat.copyWith(
      isDeleted: false,
      deletedAt: null,
      pendingSync: true,
      updatedAt: DateTime.now(),
    );
    final repo = _ref.read(categoriesRepositoryProvider);
    await repo.add(restored);
  }

  // ── Hide / Unhide ─────────────────────────────────────────────────────────

  Future<void> hideCategory(String id) async {
    final repo = _ref.read(categoriesRepositoryProvider);
    final result = await repo.hideCategory(id);
    result.fold(
      (failure) => state = state.copyWith(errorMessage: failure.message),
      (_) {},
    );
  }

  Future<void> unhideCategory(String id) async {
    final repo = _ref.read(categoriesRepositoryProvider);
    final result = await repo.unhideCategory(id);
    result.fold(
      (failure) => state = state.copyWith(errorMessage: failure.message),
      (_) {},
    );
  }

  // ── Cleanup ────────────────────────────────────────────────────────────────

  void _cancelSubscription() {
    _categoriesSub?.cancel();
    _categoriesSub = null;
  }

  @override
  void dispose() {
    _cancelSubscription();
    super.dispose();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────────────────────────────────────

final categoryListViewModelProvider =
    StateNotifierProvider<CategoryListViewModel, CategoryListState>((ref) {
      return CategoryListViewModel(
        ref: ref,
        watchCategories: ref.watch(watchCategoriesProvider),
        searchCategories: ref.watch(searchCategoriesProvider),
        deleteCategory: ref.watch(deleteCategoryProvider),
      );
    });
