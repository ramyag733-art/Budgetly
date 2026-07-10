import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_repository_provider.dart';
import 'package:budgetly/features/settings/domain/entities/app_settings.dart';
import 'package:budgetly/features/settings/domain/usecases/get_settings.dart';
import 'package:budgetly/features/settings/domain/usecases/update_theme_mode.dart';
import 'package:budgetly/features/settings/domain/usecases/update_currency.dart';
import 'package:budgetly/features/settings/domain/usecases/update_notifications.dart';
import 'package:budgetly/features/settings/domain/usecases/export_backup.dart';
import 'package:budgetly/features/settings/domain/usecases/import_backup.dart';
import 'package:budgetly/features/settings/domain/usecases/reset_application.dart';
import 'settings_providers.dart';
import 'settings_state.dart';

class SettingsViewModel extends StateNotifier<SettingsState> {
  final Ref _ref;
  final GetSettings _getSettings;
  final UpdateThemeMode _updateThemeMode;
  final UpdateCurrency _updateCurrency;
  final UpdateNotifications _updateNotifications;
  final ExportBackup _exportBackup;
  final ImportBackup _importBackup;
  final ResetApplication _resetApplication;

  SettingsViewModel({
    required Ref ref,
    required GetSettings getSettings,
    required UpdateThemeMode updateThemeMode,
    required UpdateCurrency updateCurrency,
    required UpdateNotifications updateNotifications,
    required ExportBackup exportBackup,
    required ImportBackup importBackup,
    required ResetApplication resetApplication,
  }) : _ref = ref,
       _getSettings = getSettings,
       _updateThemeMode = updateThemeMode,
       _updateCurrency = updateCurrency,
       _updateNotifications = updateNotifications,
       _exportBackup = exportBackup,
       _importBackup = importBackup,
       _resetApplication = resetApplication,
       super(SettingsState.initial()) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final settings = await _getSettings();
      state = state.copyWith(settings: settings, isLoading: false);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isLoading: false);
    }
  }

  Future<void> setThemeMode(String mode) async {
    try {
      await _updateThemeMode(mode);
      state = state.copyWith(
        settings: state.settings.copyWith(themeMode: mode),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> setCurrency(String currency) async {
    try {
      await _updateCurrency(currency);
      state = state.copyWith(
        settings: state.settings.copyWith(currency: currency),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> setNotifications({
    required bool reminders,
    required bool budgetAlerts,
    required bool goalReminders,
  }) async {
    try {
      await _updateNotifications(
        reminders: reminders,
        budgetAlerts: budgetAlerts,
        goalReminders: goalReminders,
      );
      state = state.copyWith(
        settings: state.settings.copyWith(
          remindersEnabled: reminders,
          budgetAlertsEnabled: budgetAlerts,
          goalRemindersEnabled: goalReminders,
        ),
      );
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<String?> exportData() async {
    state = state.copyWith(backupStatus: 'exporting');
    try {
      final jsonStr = await _exportBackup();
      state = state.copyWith(backupStatus: 'export_success');
      return jsonStr;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), backupStatus: 'error');
      return null;
    }
  }

  Future<bool> importData(String jsonContent) async {
    state = state.copyWith(backupStatus: 'importing');
    try {
      final success = await _importBackup(jsonContent);
      if (success) {
        state = state.copyWith(backupStatus: 'import_success');
        return true;
      } else {
        state = state.copyWith(
          errorMessage: 'Invalid backup file schema or corrupted data.',
          backupStatus: 'error',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), backupStatus: 'error');
      return false;
    }
  }

  Future<void> resetData() async {
    state = state.copyWith(isLoading: true);
    try {
      await _resetApplication();
      await loadSettings();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isLoading: false);
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    try {
      final authRepo = _ref.read(authRepositoryProvider);
      await authRepo.signOut();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isLoading: false);
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Global View Model Provider
// ─────────────────────────────────────────────────────────────────────────────

final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, SettingsState>((ref) {
      return SettingsViewModel(
        ref: ref,
        getSettings: ref.watch(getSettingsProvider),
        updateThemeMode: ref.watch(updateThemeModeProvider),
        updateCurrency: ref.watch(updateCurrencyProvider),
        updateNotifications: ref.watch(updateNotificationsProvider),
        exportBackup: ref.watch(exportBackupProvider),
        importBackup: ref.watch(importBackupProvider),
        resetApplication: ref.watch(resetApplicationProvider),
      );
    });

// ─────────────────────────────────────────────────────────────────────────────
// Dynamic App Styling Providers
// ─────────────────────────────────────────────────────────────────────────────

final appThemeModeProvider = Provider<ThemeMode>((ref) {
  final settingsState = ref.watch(settingsViewModelProvider);
  switch (settingsState.settings.themeMode) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
});

final currencySymbolProvider = Provider<String>((ref) {
  final settingsState = ref.watch(settingsViewModelProvider);
  switch (settingsState.settings.currency) {
    case 'INR':
      return '₹';
    case 'EUR':
      return '€';
    case 'GBP':
      return '£';
    default:
      return '\$';
  }
});
