import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('GameRow')
class Games extends Table {
  TextColumn get slug => text()();
  TextColumn get title => text()();
  TextColumn get platform => text()();
  TextColumn get image => text().nullable()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {slug};
}

@DataClassName('TrophyGroupRow')
class TrophyGroups extends Table {
  TextColumn get gameSlug =>
      text().references(Games, #slug, onDelete: KeyAction.cascade)();
  TextColumn get groupId => text()();
  TextColumn get name => text()();
  BoolColumn get isDlc => boolean()();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {gameSlug, groupId};
}

@DataClassName('TrophyRow')
class Trophies extends Table {
  TextColumn get gameSlug =>
      text().references(Games, #slug, onDelete: KeyAction.cascade)();
  TextColumn get id => text()();
  TextColumn get groupId => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get type => text()();
  TextColumn get icon => text().nullable()();
  BoolColumn get hidden => boolean()();
  RealColumn get rarity => real().nullable()();
  IntColumn get position => integer()();
  DateTimeColumn get earnedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {gameSlug, id};
}

@DriftDatabase(tables: [Games, TrophyGroups, Trophies])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'trophy_tracker'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}
