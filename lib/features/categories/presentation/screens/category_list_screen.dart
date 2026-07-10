import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:budgetly/app/router/router.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/presentation/providers/category_list_state.dart';
import 'package:budgetly/features/categories/presentation/providers/category_list_view_model.dart';
import 'package:budgetly/features/categories/presentation/screens/category_details_bottom_sheet.dart';
import 'package:budgetly/features/categories/presentation/widgets/category_list_tile.dart';

/// Full-screen categories manager with search, type tabs, and undo-delete.
class CategoryListScreen extends ConsumerStatefulWidget {
  const CategoryListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends ConsumerState<CategoryListScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final emeraldGreen = const Color(0xFF0CA678);

    final state = ref.watch(categoryListViewModelProvider);
    final vm = ref.read(categoryListViewModelProvider.notifier);

    // Undo-delete snackbar trigger
    ref.listen<CategoryListState>(categoryListViewModelProvider, (prev, next) {
      if (next.lastDeleted != null && prev?.lastDeleted == null) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${next.lastDeleted!.name} deleted'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'UNDO',
              onPressed: () => vm.undoDelete(),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: theme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    // Split by tab
    final allCats = state.categories;
    final incomeCats = allCats.where((c) => c.type == 'income').toList();
    final expenseCats = allCats.where((c) => c.type == 'expense').toList();

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Categories',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            labelColor: emeraldGreen,
            unselectedLabelColor: theme.hintColor,
            indicatorColor: emeraldGreen,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Income'),
              Tab(text: 'Expense'),
            ],
          ),
        ),
      ),
      body: state.isLoading
          ? Center(child: CircularProgressIndicator(color: emeraldGreen))
          : Column(
              children: [
                // ── Search bar ─────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: SearchBar(
                    controller: _searchController,
                    hintText: 'Search categories…',
                    leading: const Icon(Icons.search),
                    trailing: [
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            vm.setSearchQuery('');
                          },
                        ),
                    ],
                    onChanged: (q) => vm.setSearchQuery(q),
                    elevation: const WidgetStatePropertyAll(0),
                    backgroundColor: WidgetStatePropertyAll(
                      isDark ? Colors.grey[800] : Colors.grey[100],
                    ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                // ── Tab content ────────────────────────────────────────────
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _CategoryTabBody(categories: allCats, vm: vm),
                      _CategoryTabBody(categories: incomeCats, vm: vm),
                      _CategoryTabBody(categories: expenseCats, vm: vm),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addCategory',
        backgroundColor: emeraldGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'New Category',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () => context.pushNamed(AppRoute.addCategory),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _CategoryTabBody
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryTabBody extends StatelessWidget {
  final List<Category> categories;
  final CategoryListViewModel vm;

  const _CategoryTabBody({required this.categories, required this.vm});

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return _EmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: categories.length,
      itemBuilder: (context, i) {
        final cat = categories[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CategoryListTile(
            category: cat,
            onTap: () {
              CategoryDetailsBottomSheet.show(
                context,
                cat,
                onEdit: () =>
                    context.pushNamed(AppRoute.editCategory, extra: cat),
              );
            },
            onEdit: () => context.pushNamed(AppRoute.editCategory, extra: cat),
            onDelete: () => vm.deleteCategory(cat),
            onToggleHide: () => cat.isHidden
                ? vm.unhideCategory(cat.id)
                : vm.hideCategory(cat.id),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.category_outlined,
            size: 72,
            color: theme.hintColor.withOpacity(0.35),
          ),
          const SizedBox(height: 16),
          Text(
            'No categories found',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to create your first category.',
            style: TextStyle(
              fontSize: 13,
              color: theme.hintColor.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}
