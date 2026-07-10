import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as auth;
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_repository_provider.dart';
import 'package:budgetly/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:budgetly/features/settings/domain/entities/app_settings.dart';
import 'package:budgetly/features/settings/domain/usecases/get_settings.dart';
import 'package:budgetly/features/settings/domain/usecases/update_theme_mode.dart';
import 'package:budgetly/features/settings/domain/usecases/update_currency.dart';
import 'package:budgetly/features/settings/domain/usecases/update_notifications.dart';
import 'package:budgetly/features/settings/domain/usecases/export_backup.dart';
import 'package:budgetly/features/settings/domain/usecases/import_backup.dart';
import 'package:budgetly/features/settings/domain/usecases/reset_application.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_view_model.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_state.dart';
import 'package:budgetly/features/settings/presentation/providers/settings_providers.dart';

// Mocks
class MockGetSettings extends Mock implements GetSettings {}

class MockUpdateThemeMode extends Mock implements UpdateThemeMode {}

class MockUpdateCurrency extends Mock implements UpdateCurrency {}

class MockUpdateNotifications extends Mock implements UpdateNotifications {}

class MockExportBackup extends Mock implements ExportBackup {}

class MockImportBackup extends Mock implements ImportBackup {}

class MockResetApplication extends Mock implements ResetApplication {}

class MockAuthenticationRepository extends Mock
    implements AuthenticationRepository {}

class MockUser extends Mock implements auth.User {}

class FakeAuthNotifier extends AuthNotifier {
  FakeAuthNotifier(AuthenticationRepository repository, AuthState initialState)
    : super(repository) {
    state = initialState;
  }

  @override
  void _init() {}
}

void main() {
  late MockGetSettings getSettings;
  late MockUpdateThemeMode updateThemeMode;
  late MockUpdateCurrency updateCurrency;
  late MockUpdateNotifications updateNotifications;
  late MockExportBackup exportBackup;
  late MockImportBackup importBackup;
  late MockResetApplication resetApplication;
  late MockAuthenticationRepository authRepository;
  late MockUser mockUser;

  const sampleSettings = AppSettings(
    themeMode: 'system',
    currency: 'USD',
    language: 'en',
    remindersEnabled: true,
    budgetAlertsEnabled: true,
    goalRemindersEnabled: true,
    isFirstLaunch: false,
  );

  setUp(() {
    getSettings = MockGetSettings();
    updateThemeMode = MockUpdateThemeMode();
    updateCurrency = MockUpdateCurrency();
    updateNotifications = MockUpdateNotifications();
    exportBackup = MockExportBackup();
    importBackup = MockImportBackup();
    resetApplication = MockResetApplication();
    authRepository = MockAuthenticationRepository();
    mockUser = MockUser();

    when(() => mockUser.uid).thenReturn('user-123');
    when(() => mockUser.email).thenReturn('user@example.com');
    when(
      () => authRepository.authStateChanges(),
    ).thenAnswer((_) => Stream.value(mockUser));

    // Stubs
    when(() => getSettings()).thenAnswer((_) async => sampleSettings);
    when(() => updateThemeMode(any())).thenAnswer((_) async => {});
    when(() => updateCurrency(any())).thenAnswer((_) async => {});

    when(
      () => updateNotifications(
        reminders: any(named: 'reminders'),
        budgetAlerts: any(named: 'budgetAlerts'),
        goalReminders: any(named: 'goalReminders'),
      ),
    ).thenAnswer((_) async => {});
    when(() => exportBackup()).thenAnswer((_) async => '{"version":1}');
    when(() => importBackup(any())).thenAnswer((_) async => true);
    when(() => resetApplication()).thenAnswer((_) async => {});
    when(
      () => authRepository.signOut(),
    ).thenAnswer((_) async => const Right(unit));
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        authStateProvider.overrideWith(
          (ref) =>
              FakeAuthNotifier(authRepository, AuthAuthenticated(mockUser)),
        ),
        getSettingsProvider.overrideWithValue(getSettings),
        updateThemeModeProvider.overrideWithValue(updateThemeMode),
        updateCurrencyProvider.overrideWithValue(updateCurrency),
        updateNotificationsProvider.overrideWithValue(updateNotifications),
        exportBackupProvider.overrideWithValue(exportBackup),
        importBackupProvider.overrideWithValue(importBackup),
        resetApplicationProvider.overrideWithValue(resetApplication),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('SettingsViewModel Tests', () {
    test('initializes and loads settings state successfully', () async {
      final container = createContainer();
      // Read VM to trigger initialization
      container.read(settingsViewModelProvider);
      await Future.delayed(Duration.zero);

      final state = container.read(settingsViewModelProvider);

      expect(state.isLoading, false);
      expect(state.settings, sampleSettings);
    });

    test(
      'updating theme mode triggers update call and sets config state',
      () async {
        final container = createContainer();
        final vm = container.read(settingsViewModelProvider.notifier);
        await Future.delayed(Duration.zero);

        await vm.setThemeMode('dark');

        final state = container.read(settingsViewModelProvider);
        expect(state.settings.themeMode, 'dark');
        verify(() => updateThemeMode('dark')).called(1);
      },
    );

    test(
      'exportData queries ExportBackup usecase and sets success flag',
      () async {
        final container = createContainer();
        final vm = container.read(settingsViewModelProvider.notifier);
        await Future.delayed(Duration.zero);

        final result = await vm.exportData();

        expect(result, '{"version":1}');
        expect(
          container.read(settingsViewModelProvider).backupStatus,
          'export_success',
        );
      },
    );

    test('importData calls ImportBackup and updates status flags', () async {
      final container = createContainer();
      final vm = container.read(settingsViewModelProvider.notifier);
      await Future.delayed(Duration.zero);

      final success = await vm.importData('{"data":[]}');

      expect(success, true);
      expect(
        container.read(settingsViewModelProvider).backupStatus,
        'import_success',
      );
      verify(() => importBackup('{"data":[]}')).called(1);
    });

    test(
      'resetData clears application database and secure configurations',
      () async {
        final container = createContainer();
        final vm = container.read(settingsViewModelProvider.notifier);
        await Future.delayed(Duration.zero);

        await vm.resetData();

        verify(() => resetApplication()).called(1);
      },
    );

    test('logout calls signOut on AuthenticationRepository', () async {
      final container = createContainer();
      final vm = container.read(settingsViewModelProvider.notifier);
      await Future.delayed(Duration.zero);

      await vm.logout();

      verify(() => authRepository.signOut()).called(1);
    });
  });
}
