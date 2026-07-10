import '../entities/app_settings.dart';

abstract class SettingsRepository {
  /// Fetches the loaded configurations.
  Future<AppSettings> getSettings();

  /// Updates theme mode config.
  Future<void> updateThemeMode(String mode);

  /// Updates local default currency config.
  Future<void> updateCurrency(String currency);

  /// Updates app localization config.
  Future<void> updateLanguage(String lang);

  /// Updates notification configuration preferences.
  Future<void> updateNotificationPrefs({
    required bool reminders,
    required bool budgetAlerts,
    required bool goalReminders,
  });

  /// Exports local records database to stringified JSON.
  Future<String> exportBackup();

  /// Validates and imports stringified JSON backup into tables.
  Future<bool> importBackup(String jsonContent);

  /// Clears local sqlite database tables and resets configurations.
  Future<void> resetApplication();
}
