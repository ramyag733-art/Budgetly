import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/settings/domain/entities/app_settings.dart';
import 'package:budgetly/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final db.AppDatabase _database;
  final FlutterSecureStorage _secureStorage;

  static const _keyTheme = 'settings_theme_mode';
  static const _keyCurrency = 'settings_currency';
  static const _keyLanguage = 'settings_language';
  static const _keyReminders = 'settings_reminders';
  static const _keyBudgetAlerts = 'settings_budget_alerts';
  static const _keyGoalReminders = 'settings_goal_reminders';
  static const _keyFirstLaunch = 'settings_first_launch';

  SettingsRepositoryImpl(this._database, this._secureStorage);

  @override
  Future<AppSettings> getSettings() async {
    final theme = await _secureStorage.read(key: _keyTheme) ?? 'system';
    final currency = await _secureStorage.read(key: _keyCurrency) ?? 'USD';
    final language = await _secureStorage.read(key: _keyLanguage) ?? 'en';
    final reminders = await _secureStorage.read(key: _keyReminders) ?? 'true';
    final budgetAlerts =
        await _secureStorage.read(key: _keyBudgetAlerts) ?? 'true';
    final goalReminders =
        await _secureStorage.read(key: _keyGoalReminders) ?? 'true';
    final firstLaunch =
        await _secureStorage.read(key: _keyFirstLaunch) ?? 'true';

    return AppSettings(
      themeMode: theme,
      currency: currency,
      language: language,
      remindersEnabled: reminders == 'true',
      budgetAlertsEnabled: budgetAlerts == 'true',
      goalRemindersEnabled: goalReminders == 'true',
      isFirstLaunch: firstLaunch == 'true',
    );
  }

  @override
  Future<void> updateThemeMode(String mode) async {
    await _secureStorage.write(key: _keyTheme, value: mode);
  }

  @override
  Future<void> updateCurrency(String currency) async {
    await _secureStorage.write(key: _keyCurrency, value: currency);
  }

  @override
  Future<void> updateLanguage(String lang) async {
    await _secureStorage.write(key: _keyLanguage, value: lang);
  }

  @override
  Future<void> updateNotificationPrefs({
    required bool reminders,
    required bool budgetAlerts,
    required bool goalReminders,
  }) async {
    await _secureStorage.write(
      key: _keyReminders,
      value: reminders ? 'true' : 'false',
    );
    await _secureStorage.write(
      key: _keyBudgetAlerts,
      value: budgetAlerts ? 'true' : 'false',
    );
    await _secureStorage.write(
      key: _keyGoalReminders,
      value: goalReminders ? 'true' : 'false',
    );
  }

  @override
  Future<String> exportBackup() async {
    final txs = await _database.select(_database.transactions).get();
    final cats = await _database.select(_database.categories).get();
    final bdgts = await _database.select(_database.budgets).get();
    final gls = await _database.select(_database.goals).get();
    final contrs = await _database.select(_database.contributions).get();

    final data = {
      'version': 1,
      'categories': cats.map((c) => c.toJson()).toList(),
      'transactions': txs.map((t) => t.toJson()).toList(),
      'budgets': bdgts.map((b) => b.toJson()).toList(),
      'goals': gls.map((g) => g.toJson()).toList(),
      'contributions': contrs.map((c) => c.toJson()).toList(),
    };

    return jsonEncode(data);
  }

  @override
  Future<bool> importBackup(String jsonContent) async {
    try {
      final data = jsonDecode(jsonContent) as Map<String, dynamic>;
      if (data['version'] != 1) return false;

      final catsJson = data['categories'] as List?;
      final txsJson = data['transactions'] as List?;
      final bdgtsJson = data['budgets'] as List?;
      final goalsJson = data['goals'] as List?;
      final contrsJson = data['contributions'] as List?;

      if (catsJson == null ||
          txsJson == null ||
          bdgtsJson == null ||
          goalsJson == null ||
          contrsJson == null) {
        return false;
      }

      await _database.transaction(() async {
        // Clear all tables first
        await _database.delete(_database.transactions).go();
        await _database.delete(_database.categories).go();
        await _database.delete(_database.budgets).go();
        await _database.delete(_database.goals).go();
        await _database.delete(_database.contributions).go();

        // Restore Categories
        for (final item in catsJson) {
          final cat = db.Category.fromJson(item as Map<String, dynamic>);
          await _database.into(_database.categories).insert(cat);
        }

        // Restore Goals
        for (final item in goalsJson) {
          final goal = db.Goal.fromJson(item as Map<String, dynamic>);
          await _database.into(_database.goals).insert(goal);
        }

        // Restore Contributions
        for (final item in contrsJson) {
          final contr = db.Contribution.fromJson(item as Map<String, dynamic>);
          await _database.into(_database.contributions).insert(contr);
        }

        // Restore Budgets
        for (final item in bdgtsJson) {
          final budget = db.Budget.fromJson(item as Map<String, dynamic>);
          await _database.into(_database.budgets).insert(budget);
        }

        // Restore Transactions
        for (final item in txsJson) {
          final tx = db.Transaction.fromJson(item as Map<String, dynamic>);
          await _database.into(_database.transactions).insert(tx);
        }
      });

      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> resetApplication() async {
    await _database.transaction(() async {
      await _database.delete(_database.transactions).go();
      await _database.delete(_database.categories).go();
      await _database.delete(_database.budgets).go();
      await _database.delete(_database.goals).go();
      await _database.delete(_database.contributions).go();
    });

    await _secureStorage.delete(key: _keyTheme);
    await _secureStorage.delete(key: _keyCurrency);
    await _secureStorage.delete(key: _keyLanguage);
    await _secureStorage.delete(key: _keyReminders);
    await _secureStorage.delete(key: _keyBudgetAlerts);
    await _secureStorage.delete(key: _keyGoalReminders);
    await _secureStorage.delete(key: _keyFirstLaunch);
  }
}
