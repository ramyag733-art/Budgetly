import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/domain/usecases/add_category.dart';
import 'package:budgetly/features/categories/domain/usecases/update_category.dart';
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';
import 'category_form_state.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CategoryFormViewModel
// ─────────────────────────────────────────────────────────────────────────────

class CategoryFormViewModel extends StateNotifier<CategoryFormState> {
  final Ref _ref;
  final AddCategory _addCategory;
  final UpdateCategory _updateCategory;
  final Category? _existingCategory;
  final Uuid _uuid = const Uuid();

  CategoryFormViewModel({
    required Ref ref,
    required AddCategory addCategory,
    required UpdateCategory updateCategory,
    Category? existingCategory,
  }) : _ref = ref,
       _addCategory = addCategory,
       _updateCategory = updateCategory,
       _existingCategory = existingCategory,
       super(
         existingCategory == null
             ? CategoryFormState.initial()
             : CategoryFormState(
                 name: existingCategory.name,
                 type: existingCategory.type,
                 icon: existingCategory.icon,
                 color: existingCategory.color,
               ),
       );

  // ── Mutators ───────────────────────────────────────────────────────────────

  void updateName(String name) => state = state.copyWith(name: name);
  void updateType(String type) => state = state.copyWith(type: type);
  void updateIcon(String icon) => state = state.copyWith(icon: icon);
  void updateColor(String color) => state = state.copyWith(color: color);

  // ── Save ──────────────────────────────────────────────────────────────────

  Future<void> save() async {
    state = state.copyWith(isSaving: true, clearError: true, success: false);

    if (state.name.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Category name cannot be empty.',
        isSaving: false,
      );
      return;
    }

    final authState = _ref.read(authStateProvider);
    final String? userId = authState.when(
      loading: () => null,
      authenticated: (user) => user.uid,
      unauthenticated: () => null,
      error: (_, __) => null,
    );

    if (userId == null) {
      state = state.copyWith(
        errorMessage: 'User is not authenticated.',
        isSaving: false,
      );
      return;
    }

    final now = DateTime.now();

    if (_existingCategory != null) {
      final updated = _existingCategory.copyWith(
        name: state.name.trim(),
        type: state.type,
        icon: state.icon,
        color: state.color,
        updatedAt: now,
        pendingSync: true,
      );
      final result = await _updateCategory(updated);
      result.fold(
        (failure) => state = state.copyWith(
          errorMessage: failure.message,
          isSaving: false,
        ),
        (_) => state = state.copyWith(isSaving: false, success: true),
      );
    } else {
      final newCategory = Category(
        id: _uuid.v4(),
        userId: userId,
        name: state.name.trim(),
        type: state.type,
        icon: state.icon,
        color: state.color,
        isDefault: false,
        updatedAt: now,
        pendingSync: true,
      );
      final result = await _addCategory(newCategory);
      result.fold(
        (failure) => state = state.copyWith(
          errorMessage: failure.message,
          isSaving: false,
        ),
        (_) => state = state.copyWith(
          isSaving: false,
          success: true,
          newCategoryId: newCategory.id,
        ),
      );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Provider (family — keyed on existing Category?)
// ─────────────────────────────────────────────────────────────────────────────

final categoryFormViewModelProvider = StateNotifierProvider.autoDispose
    .family<CategoryFormViewModel, CategoryFormState, Category?>((
      ref,
      existing,
    ) {
      return CategoryFormViewModel(
        ref: ref,
        addCategory: ref.watch(addCategoryProvider),
        updateCategory: ref.watch(updateCategoryProvider),
        existingCategory: existing,
      );
    });
