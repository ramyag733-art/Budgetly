import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

// --- TABLE DEFINITIONS ---

@TableIndex(name: 'cat_user_is_deleted', columns: {#userId, #isDeleted})
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // income | expense
  TextColumn get icon => text()();
  TextColumn get color => text()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isHidden => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(
  name: 'tx_user_is_deleted_date',
  columns: {#userId, #isDeleted, #date},
)
@TableIndex(name: 'tx_category_id', columns: {#categoryId})
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get type => text()(); // income | expense
  RealColumn get amount => real()();
  TextColumn get categoryId => text().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get note => text().nullable()();
  DateTimeColumn get date => dateTime()();
  TextColumn get attachmentUrl => text().nullable()();
  TextColumn get recurrenceRule => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(
  name: 'budget_user_category_is_deleted',
  columns: {#userId, #categoryId, #isDeleted},
)
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get categoryId => text().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();
  RealColumn get amount => real()();
  IntColumn get periodMonth => integer()();
  IntColumn get periodYear => integer()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'goal_user_is_deleted', columns: {#userId, #isDeleted})
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  RealColumn get targetAmount => real()();
  DateTimeColumn get targetDate => dateTime().nullable()();
  TextColumn get iconKey => text()();
  TextColumn get colorKey => text()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(
  name: 'contribution_goal_is_deleted',
  columns: {#goalId, #isDeleted},
)
class Contributions extends Table {
  TextColumn get id => text()();
  TextColumn get goalId =>
      text().references(Goals, #id, onDelete: KeyAction.cascade)();
  RealColumn get amount => real()();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// --- DATABASE CLASS ---

@DriftDatabase(
  tables: [Categories, Transactions, Budgets, Goals, Contributions],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Drop and recreate all tables for clean migration during development
        for (final table in allTables) {
          await m.deleteTable(table.aliasedName);
        }
        await m.createAll();
      }
      if (from < 3) {
        // Non-destructive upgrade from version 2 to 3: add indexes safely
        await customStatement(
          'CREATE INDEX IF NOT EXISTS cat_user_is_deleted ON categories (user_id, is_deleted)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS tx_user_is_deleted_date ON transactions (user_id, is_deleted, date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS tx_category_id ON transactions (category_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS budget_user_category_is_deleted ON budgets (user_id, category_id, is_deleted)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS goal_user_is_deleted ON goals (user_id, is_deleted)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS contribution_goal_is_deleted ON contributions (goal_id, is_deleted)',
        );
      }
    },
    beforeOpen: (details) async {
      // Enable foreign keys in SQLite
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'budgetly.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
