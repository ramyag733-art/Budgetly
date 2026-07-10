import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/analytics/domain/entities/analytics_summary.dart';
import 'package:budgetly/features/analytics/domain/entities/expense_by_category.dart';
import 'package:budgetly/features/analytics/domain/entities/income_expense_trend.dart';
import 'package:budgetly/features/analytics/domain/entities/monthly_analytics.dart';
import 'package:budgetly/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final db.AppDatabase _database;

  AnalyticsRepositoryImpl(this._database);

  Stream<List<TypedResult>> _watchJoinedTransactions(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    final query = _database.select(_database.transactions).join([
      leftOuterJoin(
        _database.categories,
        _database.categories.id.equalsExp(_database.transactions.categoryId),
      ),
    ]);

    query.where(_database.transactions.userId.equals(userId));
    query.where(_database.transactions.isDeleted.equals(false));
    query.where(_database.transactions.date.isBetweenValues(start, end));
    query.orderBy([OrderingTerm.asc(_database.transactions.date)]);

    return query.watch();
  }

  @override
  Stream<AnalyticsSummary> watchSummary(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return _watchJoinedTransactions(userId, start, end).map((rows) {
      double totalIncome = 0.0;
      double totalExpense = 0.0;

      final expenseByCategorySum = <String, double>{};
      final incomeByCategorySum = <String, double>{};

      for (final row in rows) {
        final tx = row.readTable(_database.transactions);
        final cat = row.readTableOrNull(_database.categories);

        final catName = cat?.name ?? 'Uncategorized';
        final isIncome = tx.type == 'income';

        if (isIncome) {
          totalIncome += tx.amount;
          incomeByCategorySum[catName] =
              (incomeByCategorySum[catName] ?? 0.0) + tx.amount;
        } else {
          totalExpense += tx.amount;
          expenseByCategorySum[catName] =
              (expenseByCategorySum[catName] ?? 0.0) + tx.amount;
        }
      }

      String? highestSpending;
      double maxSpending = -1.0;
      expenseByCategorySum.forEach((catName, sum) {
        if (sum > maxSpending) {
          maxSpending = sum;
          highestSpending = catName;
        }
      });

      String? highestIncome;
      double maxIncome = -1.0;
      incomeByCategorySum.forEach((catName, sum) {
        if (sum > maxIncome) {
          maxIncome = sum;
          highestIncome = catName;
        }
      });

      return AnalyticsSummary(
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        savings: totalIncome - totalExpense,
        netBalance: totalIncome - totalExpense,
        highestSpendingCategory: highestSpending,
        highestIncomeCategory: highestIncome,
      );
    });
  }

  @override
  Stream<List<ExpenseByCategory>> watchExpenseByCategory(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return _watchJoinedTransactions(userId, start, end).map((rows) {
      final categorySums = <String, _CategoryAmountTuple>{};
      double totalExpense = 0.0;

      for (final row in rows) {
        final tx = row.readTable(_database.transactions);
        final cat = row.readTableOrNull(_database.categories);

        if (tx.type == 'income') continue;

        totalExpense += tx.amount;

        final catId = cat?.id ?? 'uncategorized';
        final catName = cat?.name ?? 'Uncategorized';
        final catColor = cat?.color ?? '0xFF9E9E9E'; // Gray
        final catIcon = cat?.icon ?? 'help_outline';

        final existing = categorySums[catId];
        if (existing == null) {
          categorySums[catId] = _CategoryAmountTuple(
            catId,
            catName,
            catColor,
            catIcon,
            tx.amount,
          );
        } else {
          existing.amount += tx.amount;
        }
      }

      final list = categorySums.values.map((tuple) {
        final percentage = totalExpense > 0
            ? (tuple.amount / totalExpense)
            : 0.0;
        return ExpenseByCategory(
          categoryId: tuple.id,
          categoryName: tuple.name,
          categoryColor: tuple.color,
          categoryIcon: tuple.icon,
          amount: tuple.amount,
          percentage: percentage,
        );
      }).toList();

      list.sort((a, b) => b.amount.compareTo(a.amount));
      return list;
    });
  }

  @override
  Stream<List<IncomeExpenseTrend>> watchIncomeExpenseTrend(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return _watchJoinedTransactions(userId, start, end).map((rows) {
      final trendMap = <DateTime, _TrendValues>{};

      for (final row in rows) {
        final tx = row.readTable(_database.transactions);
        final dateNormalized = DateTime(
          tx.date.year,
          tx.date.month,
          tx.date.day,
        );

        final existing =
            trendMap[dateNormalized] ?? const _TrendValues(0.0, 0.0);
        if (tx.type == 'income') {
          trendMap[dateNormalized] = _TrendValues(
            existing.income + tx.amount,
            existing.expense,
          );
        } else {
          trendMap[dateNormalized] = _TrendValues(
            existing.income,
            existing.expense + tx.amount,
          );
        }
      }

      final list = trendMap.entries.map((e) {
        return IncomeExpenseTrend(
          date: e.key,
          income: e.value.income,
          expense: e.value.expense,
        );
      }).toList();

      list.sort((a, b) => a.date.compareTo(b.date));
      return list;
    });
  }

  @override
  Stream<List<MonthlyAnalytics>> watchMonthlyAnalytics(
    String userId,
    DateTime start,
    DateTime end,
  ) {
    return _watchJoinedTransactions(userId, start, end).map((rows) {
      final monthMap = <String, _MonthlyTotals>{};
      final chronologicalKeys = <String>[];

      for (final row in rows) {
        final tx = row.readTable(_database.transactions);
        final key = DateFormat('yyyy-MM').format(tx.date); // e.g. 2026-07
        final displayName = DateFormat('MMM').format(tx.date); // e.g. Jul

        if (!chronologicalKeys.contains(key)) {
          chronologicalKeys.add(key);
        }

        final existing = monthMap[key] ?? _MonthlyTotals(displayName, 0.0, 0.0);
        if (tx.type == 'income') {
          existing.income += tx.amount;
        } else {
          existing.expense += tx.amount;
        }
        monthMap[key] = existing;
      }

      chronologicalKeys.sort();

      return chronologicalKeys.map((key) {
        final val = monthMap[key]!;
        return MonthlyAnalytics(
          monthName: val.displayName,
          income: val.income,
          expense: val.expense,
          savings: val.income - val.expense,
        );
      }).toList();
    });
  }
}

class _CategoryAmountTuple {
  final String id;
  final String name;
  final String color;
  final String icon;
  double amount;

  _CategoryAmountTuple(this.id, this.name, this.color, this.icon, this.amount);
}

class _TrendValues {
  final double income;
  final double expense;
  const _TrendValues(this.income, this.expense);
}

class _MonthlyTotals {
  final String displayName;
  double income;
  double expense;
  _MonthlyTotals(this.displayName, this.income, this.expense);
}
