import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as auth;
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/domain/failures/category_failure.dart';
import 'package:budgetly/features/categories/domain/repositories/categories_repository.dart';
import 'package:budgetly/features/categories/domain/usecases/add_category.dart';
import 'package:budgetly/features/categories/domain/usecases/delete_category.dart';
import 'package:budgetly/features/categories/domain/usecases/search_categories.dart';
import 'package:budgetly/features/categories/domain/usecases/update_category.dart';
import 'package:budgetly/features/categories/domain/usecases/watch_categories.dart';
import 'package:budgetly/features/categories/presentation/providers/category_form_view_model.dart';
import 'package:budgetly/features/categories/presentation/providers/category_list_view_model.dart';
import 'package:budgetly/features/categories/presentation/providers/categories_providers.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Mocks
// ─────────────────────────────────────────────────────────────────────────────

class MockCategoriesRepository extends Mock implements CategoriesRepository {}

class MockRef extends Mock implements Ref {}

class MockProviderSubscription<T> extends Mock
    implements ProviderSubscription<T> {}

// ─────────────────────────────────────────────────────────────────────────────
// Fixtures
// ─────────────────────────────────────────────────────────────────────────────

final _testUser = auth.User(
  uid: 'u-1',
  email: 'test@example.com',
  isAnonymous: false,
  isEmailVerified: true,
);

final _baseCategory = Category(
  id: 'cat-1',
  userId: 'u-1',
  name: 'Food',
  type: 'expense',
  icon: 'restaurant',
  color: '0xFFE03131',
  updatedAt: DateTime(2026, 7, 6),
);

// ─────────────────────────────────────────────────────────────────────────────
// Tests
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  late MockCategoriesRepository mockRepo;
  late MockRef mockRef;

  setUp(() {
    mockRepo = MockCategoriesRepository();
    mockRef = MockRef();

    registerFallbackValue(_baseCategory);

    final mockSub = MockProviderSubscription<AuthState>();

    // Stub Ref to return authenticated user for both read and listen
    when(
      () => mockRef.read(authStateProvider),
    ).thenReturn(AuthAuthenticated(_testUser));
    when(
      () => mockRef.listen<AuthState>(
        authStateProvider,
        any(),
        fireImmediately: any(named: 'fireImmediately'),
      ),
    ).thenAnswer((invocation) {
      final listener =
          invocation.positionalArguments[1]
              as void Function(AuthState?, AuthState);
      listener(null, AuthAuthenticated(_testUser));
      return mockSub;
    });

    when(() => mockRef.read(categoriesRepositoryProvider)).thenReturn(mockRepo);
  });

  // ── CategoryListViewModel ─────────────────────────────────────────────────

  group('CategoryListViewModel Tests', () {
    CategoryListViewModel _makeVm({Stream<List<Category>>? categoryStream}) {
      final stream = categoryStream ?? Stream.value([_baseCategory]);
      when(() => mockRepo.watchAll(any())).thenAnswer((_) => stream);

      return CategoryListViewModel(
        ref: mockRef,
        watchCategories: WatchCategories(mockRepo),
        searchCategories: const SearchCategories(),
        deleteCategory: DeleteCategory(mockRepo),
      );
    }

    test('initialises in loading state before auth resolves', () {
      when(
        () => mockRef.listen<AuthState>(
          authStateProvider,
          any(),
          fireImmediately: any(named: 'fireImmediately'),
        ),
      ).thenAnswer((_) => MockProviderSubscription<AuthState>());

      final vm = _makeVm();
      // Before auth stream fires, state is loading
      expect(vm.state.isLoading, true);
    });

    test(
      'categories populated after authenticated user emits stream',
      () async {
        final vm = _makeVm(categoryStream: Stream.value([_baseCategory]));
        await Future.delayed(const Duration(milliseconds: 20));

        expect(vm.state.isLoading, false);
        expect(vm.state.categories, contains(_baseCategory));
      },
    );

    test('setSearchQuery filters list in memory', () async {
      final cat2 = _baseCategory.copyWith(
        id: 'cat-2',
        name: 'Transport',
        icon: 'directions_car',
      );

      when(
        () => mockRepo.watchAll(any()),
      ).thenAnswer((_) => Stream.value([_baseCategory, cat2]));

      final vm = CategoryListViewModel(
        ref: mockRef,
        watchCategories: WatchCategories(mockRepo),
        searchCategories: const SearchCategories(),
        deleteCategory: DeleteCategory(mockRepo),
      );

      await Future.delayed(const Duration(milliseconds: 20));

      vm.setSearchQuery('trans');
      expect(vm.state.categories.length, 1);
      expect(vm.state.categories.first.name, 'Transport');
    });

    test('deleteCategory stores lastDeleted for undo support', () async {
      when(
        () => mockRepo.deleteCategory(any()),
      ).thenAnswer((_) async => const Right(null));

      final vm = _makeVm(categoryStream: Stream.value([_baseCategory]));
      await Future.delayed(const Duration(milliseconds: 20));

      await vm.deleteCategory(_baseCategory);

      expect(vm.state.lastDeleted, _baseCategory);
    });

    test('deleteCategory stores error on repository failure', () async {
      when(() => mockRepo.deleteCategory(any())).thenAnswer(
        (_) async => const Left(CategoryDatabaseFailure('Delete failed')),
      );

      final vm = _makeVm(categoryStream: Stream.value([_baseCategory]));
      await Future.delayed(const Duration(milliseconds: 20));

      await vm.deleteCategory(_baseCategory);

      expect(vm.state.errorMessage, 'Delete failed');
    });
  });

  // ── CategoryFormViewModel ─────────────────────────────────────────────────

  group('CategoryFormViewModel Tests', () {
    CategoryFormViewModel _makeVm({Category? existing}) {
      return CategoryFormViewModel(
        ref: mockRef,
        addCategory: AddCategory(mockRepo),
        updateCategory: UpdateCategory(mockRepo),
        existingCategory: existing,
      );
    }

    test('initialises with default state in Add mode', () {
      final vm = _makeVm();
      expect(vm.state.name, '');
      expect(vm.state.type, 'expense');
      expect(vm.state.isSaving, false);
      expect(vm.state.success, false);
    });

    test('initialises populated in Edit mode', () {
      final vm = _makeVm(existing: _baseCategory);
      expect(vm.state.name, 'Food');
      expect(vm.state.type, 'expense');
      expect(vm.state.icon, 'restaurant');
    });

    test('save() fails with UI validation error on empty name', () async {
      final vm = _makeVm();
      await vm.save();
      expect(vm.state.errorMessage, isNotNull);
      expect(vm.state.isSaving, false);
    });

    test('save() calls addCategory on valid Add input', () async {
      when(
        () => mockRepo.add(any()),
      ).thenAnswer((_) async => const Right(null));

      final vm = _makeVm();
      vm.updateName('Coffee');
      await vm.save();

      verify(() => mockRepo.add(any())).called(1);
      expect(vm.state.success, true);
    });

    test('save() calls updateCategory in Edit mode', () async {
      when(
        () => mockRepo.updateCategory(any()),
      ).thenAnswer((_) async => const Right(null));

      final vm = _makeVm(existing: _baseCategory);
      vm.updateName('Fine Dining');
      await vm.save();

      verify(() => mockRepo.updateCategory(any())).called(1);
      expect(vm.state.success, true);
    });

    test('save() persists repository failure message in state', () async {
      when(() => mockRepo.add(any())).thenAnswer(
        (_) async => const Left(CategoryDatabaseFailure('DB write failed')),
      );

      final vm = _makeVm();
      vm.updateName('Coffee');
      await vm.save();

      expect(vm.state.errorMessage, 'DB write failed');
    });

    test('updateType changes the form state type', () {
      final vm = _makeVm();
      vm.updateType('income');
      expect(vm.state.type, 'income');
    });

    test('updateIcon changes the form state icon', () {
      final vm = _makeVm();
      vm.updateIcon('flight');
      expect(vm.state.icon, 'flight');
    });

    test('updateColor changes the form state color', () {
      final vm = _makeVm();
      vm.updateColor('0xFF1C7ED6');
      expect(vm.state.color, '0xFF1C7ED6');
    });
  });
}
