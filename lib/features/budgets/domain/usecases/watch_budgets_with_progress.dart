import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:budgetly/features/budgets/domain/entities/budget.dart';
import 'package:budgetly/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:budgetly/features/categories/domain/entities/category.dart';
import 'package:budgetly/features/categories/domain/repositories/categories_repository.dart';
import 'package:budgetly/features/transactions/domain/entities/transaction.dart';
import 'package:budgetly/features/transactions/domain/repositories/transactions_repository.dart';

class BudgetProgressItem extends Equatable {
  final Budget budget;
  final String? categoryName; // Null means overall budget
  final String? categoryIcon;
  final String? categoryColor;
  final double spentAmount;
  final double progressPercent;

  const BudgetProgressItem({
    required this.budget,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.spentAmount,
    required this.progressPercent,
  });

  @override
  List<Object?> get props => [
    budget,
    categoryName,
    categoryIcon,
    categoryColor,
    spentAmount,
    progressPercent,
  ];
}

class WatchBudgetsWithProgress {
  final BudgetsRepository budgetsRepository;
  final CategoriesRepository categoriesRepository;
  final TransactionsRepository transactionsRepository;

  WatchBudgetsWithProgress({
    required this.budgetsRepository,
    required this.categoriesRepository,
    required this.transactionsRepository,
  });

  Stream<List<BudgetProgressItem>> call(String userId, int month, int year) {
    final controller = StreamController<List<BudgetProgressItem>>();

    List<Budget>? lastBudgets;
    List<Category>? lastCategories;
    List<Transaction>? lastTransactions;

    void update() {
      if (lastBudgets == null ||
          lastCategories == null ||
          lastTransactions == null) {
        return;
      }

      // Group categories by ID
      final catMap = {for (final c in lastCategories!) c.id: c};

      // Filter transactions for this month/year that are non-deleted expenses
      final monthlyExpenses = lastTransactions!.where((tx) {
        return !tx.isDeleted &&
            tx.type == 'expense' &&
            tx.transactionDate.month == month &&
            tx.transactionDate.year == year;
      }).toList();

      // Sum spent per category
      final spentByCategory = <String, double>{};
      double totalSpent = 0.0;
      for (final tx in monthlyExpenses) {
        totalSpent += tx.amount;
        if (tx.categoryId != null) {
          spentByCategory[tx.categoryId!] =
              (spentByCategory[tx.categoryId!] ?? 0.0) + tx.amount;
        }
      }

      final List<BudgetProgressItem> items = [];
      for (final b in lastBudgets!) {
        double spent = 0.0;
        String? catName;
        String? catIcon;
        String? catColor;

        if (b.categoryId == null) {
          // Overall budget
          spent = totalSpent;
          catName = 'Overall';
        } else {
          spent = spentByCategory[b.categoryId!] ?? 0.0;
          final cat = catMap[b.categoryId!];
          catName = cat?.name ?? 'Unknown';
          catIcon = cat?.icon;
          catColor = cat?.color;
        }

        final percent = b.amount > 0 ? (spent / b.amount) : 0.0;

        items.add(
          BudgetProgressItem(
            budget: b,
            categoryName: catName,
            categoryIcon: catIcon,
            categoryColor: catColor,
            spentAmount: spent,
            progressPercent: percent,
          ),
        );
      }

      controller.add(items);
    }

    final budgetsSub = budgetsRepository.watchAll(userId, month, year).listen((
      budgets,
    ) {
      lastBudgets = budgets;
      update();
    }, onError: controller.addError);

    final categoriesSub = categoriesRepository.watchAll(userId).listen((
      categories,
    ) {
      lastCategories = categories;
      update();
    }, onError: controller.addError);

    final transactionsSub = transactionsRepository.watchAll(userId).listen((
      transactions,
    ) {
      lastTransactions = transactions;
      update();
    }, onError: controller.addError);

    controller.onCancel = () {
      budgetsSub.cancel();
      categoriesSub.cancel();
      transactionsSub.cancel();
    };

    return controller.stream;
  }
}
