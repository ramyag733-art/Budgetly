import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/settings/domain/entities/app_settings.dart';
import 'package:budgetly/features/settings/domain/repositories/settings_repository.dart';
import 'package:budgetly/features/settings/domain/usecases/get_settings.dart';
import 'package:budgetly/features/settings/domain/usecases/update_theme_mode.dart';
import 'package:budgetly/features/settings/domain/usecases/update_currency.dart';
import 'package:budgetly/features/settings/domain/usecases/update_notifications.dart';
import 'package:budgetly/features/settings/domain/usecases/export_backup.dart';
import 'package:budgetly/features/settings/domain/usecases/import_backup.dart';
import 'package:budgetly/features/settings/domain/usecases/reset_application.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository repository;
  late GetSettings getSettings;
  late UpdateThemeMode updateThemeMode;
  late UpdateCurrency updateCurrency;
  late UpdateNotifications updateNotifications;
  late ExportBackup exportBackup;
  late ImportBackup importBackup;
  late ResetApplication resetApplication;

  const sampleSettings = AppSettings(
    themeMode: 'dark',
    currency: 'INR',
    language: 'en',
    remindersEnabled: false,
    budgetAlertsEnabled: false,
    goalRemindersEnabled: false,
    isFirstLaunch: false,
  );

  setUp(() {
    repository = MockSettingsRepository();
    getSettings = GetSettings(repository);
    updateThemeMode = UpdateThemeMode(repository);
    updateCurrency = UpdateCurrency(repository);
    updateNotifications = UpdateNotifications(repository);
    exportBackup = ExportBackup(repository);
    importBackup = ImportBackup(repository);
    resetApplication = ResetApplication(repository);
  });

  group('Settings Domain Use Cases Tests', () {
    test('GetSettings returns valid AppSettings from repository', () async {
      when(
        () => repository.getSettings(),
      ).thenAnswer((_) async => sampleSettings);

      final result = await getSettings();

      expect(result, sampleSettings);
      verify(() => repository.getSettings()).called(1);
    });

    test('UpdateThemeMode calls repository.updateThemeMode', () async {
      when(() => repository.updateThemeMode(any())).thenAnswer((_) async => {});

      await updateThemeMode('system');

      verify(() => repository.updateThemeMode('system')).called(1);
    });

    test('UpdateCurrency calls repository.updateCurrency', () async {
      when(() => repository.updateCurrency(any())).thenAnswer((_) async => {});

      await updateCurrency('EUR');

      verify(() => repository.updateCurrency('EUR')).called(1);
    });

    test(
      'UpdateNotifications calls repository.updateNotificationPrefs',
      () async {
        when(
          () => repository.updateNotificationPrefs(
            reminders: any(named: 'reminders'),
            budgetAlerts: any(named: 'budgetAlerts'),
            goalReminders: any(named: 'goalReminders'),
          ),
        ).thenAnswer((_) async => {});

        await updateNotifications(
          reminders: true,
          budgetAlerts: false,
          goalReminders: true,
        );

        verify(
          () => repository.updateNotificationPrefs(
            reminders: true,
            budgetAlerts: false,
            goalReminders: true,
          ),
        ).called(1);
      },
    );

    test('ExportBackup delegates to repository', () async {
      when(
        () => repository.exportBackup(),
      ).thenAnswer((_) async => '{"version":1}');

      final result = await exportBackup();

      expect(result, '{"version":1}');
      verify(() => repository.exportBackup()).called(1);
    });

    test('ImportBackup delegates to repository', () async {
      when(() => repository.importBackup(any())).thenAnswer((_) async => true);

      final result = await importBackup('{"data":[]}');

      expect(result, true);
      verify(() => repository.importBackup('{"data":[]}')).called(1);
    });

    test('ResetApplication calls repository.resetApplication', () async {
      when(() => repository.resetApplication()).thenAnswer((_) async => {});

      await resetApplication();

      verify(() => repository.resetApplication()).called(1);
    });
  });
}
