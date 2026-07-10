import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/core/di/di.dart';
import 'package:budgetly/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:budgetly/features/settings/domain/repositories/settings_repository.dart';
import 'package:budgetly/features/settings/domain/usecases/get_settings.dart';
import 'package:budgetly/features/settings/domain/usecases/update_theme_mode.dart';
import 'package:budgetly/features/settings/domain/usecases/update_currency.dart';
import 'package:budgetly/features/settings/domain/usecases/update_notifications.dart';
import 'package:budgetly/features/settings/domain/usecases/export_backup.dart';
import 'package:budgetly/features/settings/domain/usecases/import_backup.dart';
import 'package:budgetly/features/settings/domain/usecases/reset_application.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Repository Provider
// ─────────────────────────────────────────────────────────────────────────────

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return SettingsRepositoryImpl(db, secureStorage);
});

// ─────────────────────────────────────────────────────────────────────────────
// Use Case Providers
// ─────────────────────────────────────────────────────────────────────────────

final getSettingsProvider = Provider<GetSettings>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return GetSettings(repo);
});

final updateThemeModeProvider = Provider<UpdateThemeMode>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return UpdateThemeMode(repo);
});

final updateCurrencyProvider = Provider<UpdateCurrency>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return UpdateCurrency(repo);
});

final updateNotificationsProvider = Provider<UpdateNotifications>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return UpdateNotifications(repo);
});

final exportBackupProvider = Provider<ExportBackup>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return ExportBackup(repo);
});

final importBackupProvider = Provider<ImportBackup>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return ImportBackup(repo);
});

final resetApplicationProvider = Provider<ResetApplication>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return ResetApplication(repo);
});
