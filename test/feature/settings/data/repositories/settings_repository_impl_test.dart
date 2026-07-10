import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/core/database/database.dart' as db;
import 'package:budgetly/features/settings/data/repositories/settings_repository_impl.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late db.AppDatabase database;
  late MockFlutterSecureStorage secureStorage;
  late SettingsRepositoryImpl repository;

  final testDate = DateTime(2026, 7, 7);

  setUp(() {
    database = db.AppDatabase.memory();
    secureStorage = MockFlutterSecureStorage();
    repository = SettingsRepositoryImpl(database, secureStorage);

    // Default secure storage stubs
    when(
      () => secureStorage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => null);
    when(
      () => secureStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async => {});
    when(
      () => secureStorage.delete(key: any(named: 'key')),
    ).thenAnswer((_) async => {});
  });

  tearDown(() async {
    await database.close();
  });

  group('SettingsRepositoryImpl Integration Tests', () {
    test('getSettings returns defaults when storage is empty', () async {
      final settings = await repository.getSettings();

      expect(settings.themeMode, 'system');
      expect(settings.currency, 'USD');
      expect(settings.language, 'en');
      expect(settings.remindersEnabled, true);
    });

    test('updateThemeMode writes correct value to storage', () async {
      await repository.updateThemeMode('dark');
      verify(
        () => secureStorage.write(key: 'settings_theme_mode', value: 'dark'),
      ).called(1);
    });

    test(
      'exportBackup queries databases and converts records to json',
      () async {
        // Seed a category
        await database
            .into(database.categories)
            .insert(
              db.CategoriesCompanion.insert(
                id: 'cat-1',
                userId: 'user-1',
                name: 'Rent',
                type: 'expense',
                icon: 'home',
                color: '0xFF112233',
                updatedAt: testDate,
              ),
            );

        final jsonStr = await repository.exportBackup();
        final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;

        expect(decoded['version'], 1);
        expect(decoded['categories'].length, 1);
        expect(decoded['categories'][0]['id'], 'cat-1');
      },
    );

    test(
      'importBackup clears database, validates keys, and inserts new records',
      () async {
        // Create valid JSON string
        final backupData = {
          'version': 1,
          'categories': [
            {
              'id': 'cat-imported',
              'userId': 'user-1',
              'name': 'Salary',
              'type': 'income',
              'icon': 'work',
              'color': '0xFF998877',
              'isDefault': false,
              'isHidden': false,
              'isDeleted': false,
              'deletedAt': null,
              'updatedAt': testDate.toIso8601String(),
              'pendingSync': true,
              'serverUpdatedAt': null,
            },
          ],
          'transactions': [],
          'budgets': [],
          'goals': [],
          'contributions': [],
        };

        final success = await repository.importBackup(jsonEncode(backupData));
        expect(success, true);

        // Verify insertion
        final list = await database.select(database.categories).get();
        expect(list.length, 1);
        expect(list.first.id, 'cat-imported');
        expect(list.first.name, 'Salary');
      },
    );

    test('importBackup rejects invalid version mapping keys', () async {
      final success = await repository.importBackup(jsonEncode({'version': 2}));
      expect(success, false);
    });

    test(
      'resetApplication deletes secure storage properties and Drift records',
      () async {
        // Seed a category
        await database
            .into(database.categories)
            .insert(
              db.CategoriesCompanion.insert(
                id: 'cat-2',
                userId: 'user-1',
                name: 'Food',
                type: 'expense',
                icon: 'restaurant',
                color: '0xFF223344',
                updatedAt: testDate,
              ),
            );

        await repository.resetApplication();

        final list = await database.select(database.categories).get();
        expect(list.isEmpty, true);
        verify(
          () => secureStorage.delete(key: 'settings_theme_mode'),
        ).called(1);
      },
    );
  });
}
