import 'package:drift/drift.dart';

import '../../../core/domain/models.dart';
import 'app_database.dart';

/// Dépôt local de la bibliothèque : jeux importés, trophées et dates d'obtention.
class LibraryRepository {
  LibraryRepository(this._db);

  final AppDatabase _db;

  Stream<List<LibraryGame>> watchLibrary() {
    final query = _db.select(_db.games).join([
      leftOuterJoin(
        _db.trophyGroups,
        _db.trophyGroups.gameSlug.equalsExp(_db.games.slug),
      ),
      leftOuterJoin(
        _db.trophies,
        _db.trophies.gameSlug.equalsExp(_db.games.slug) &
            _db.trophies.groupId.equalsExp(_db.trophyGroups.groupId),
      ),
    ]);
    return query.watch().map(_mapRows);
  }

  Stream<LibraryGame?> watchGame(String slug) {
    return watchLibrary().map((library) {
      for (final entry in library) {
        if (entry.game.slug == slug) return entry;
      }
      return null;
    });
  }

  Future<bool> hasGame(String slug) async {
    final row = await (_db.select(
      _db.games,
    )..where((t) => t.slug.equals(slug))).getSingleOrNull();
    return row != null;
  }

  /// Enregistre un jeu et toute sa liste de trophées (sans écraser un jeu déjà
  /// présent, pour préserver la progression locale).
  Future<void> importGame(GameDetail detail) async {
    await _db.transaction(() async {
      if (await hasGame(detail.slug)) return;

      await _db
          .into(_db.games)
          .insert(
            GamesCompanion.insert(
              slug: detail.slug,
              title: detail.title,
              platform: detail.platform,
              image: Value(detail.image),
              addedAt: DateTime.now(),
            ),
          );

      var groupPosition = 0;
      for (final group in detail.groups) {
        await _db
            .into(_db.trophyGroups)
            .insert(
              TrophyGroupsCompanion.insert(
                gameSlug: detail.slug,
                groupId: group.id,
                name: group.name,
                isDlc: group.isDlc,
                position: groupPosition++,
              ),
            );
        var trophyPosition = 0;
        for (final trophy in group.trophies) {
          await _db
              .into(_db.trophies)
              .insert(
                TrophiesCompanion.insert(
                  gameSlug: detail.slug,
                  id: trophy.id,
                  groupId: group.id,
                  name: trophy.name,
                  nameEn: Value(trophy.nameEn),
                  description: trophy.description,
                  type: trophy.type.name,
                  icon: Value(trophy.icon),
                  hidden: trophy.hidden,
                  rarity: Value(trophy.rarity),
                  position: trophyPosition++,
                  earnedAt: const Value(null),
                ),
              );
        }
      }
    });
  }

  /// Coche ou décoche un trophée (la date d'obtention est enregistrée).
  Future<void> toggleTrophy(String gameSlug, String trophyId) async {
    final row =
        await (_db.select(_db.trophies)..where(
              (t) => t.gameSlug.equals(gameSlug) & t.id.equals(trophyId),
            ))
            .getSingleOrNull();
    if (row == null) return;

    final earnedAt = row.earnedAt == null ? DateTime.now() : null;
    await (_db.update(_db.trophies)
          ..where((t) => t.gameSlug.equals(gameSlug) & t.id.equals(trophyId)))
        .write(TrophiesCompanion(earnedAt: Value(earnedAt)));
  }

  /// Coche ou décoche tous les trophées d'un groupe (jeu de base ou DLC).
  Future<void> setGroupEarned(
    String gameSlug,
    String groupId,
    bool earned,
  ) async {
    final now = DateTime.now();
    await (_db.update(_db.trophies)..where((t) {
          final base = t.gameSlug.equals(gameSlug) & t.groupId.equals(groupId);
          return earned
              ? base & t.earnedAt.isNull()
              : base & t.earnedAt.isNotNull();
        }))
        .write(TrophiesCompanion(earnedAt: Value(earned ? now : null)));
  }

  Future<void> removeGame(String slug) async {
    await (_db.delete(_db.games)..where((t) => t.slug.equals(slug))).go();
  }

  /// Relit un jeu depuis la base (première émission du flux).
  Future<LibraryGame?> getGame(String slug) => watchGame(slug).first;

  /// Vrai si au moins un trophée du jeu n'a pas encore son nom anglais
  /// (jeux importés avant l'ajout de la colonne `name_en`).
  Future<bool> hasMissingEnglishNames(String slug) async {
    final rows = await (_db.select(
      _db.trophies,
    )..where((t) => t.gameSlug.equals(slug) & t.nameEn.isNull())).get();
    return rows.isNotEmpty;
  }

  Future<void> updateEnglishNames(
    String gameSlug,
    Map<String, String> namesByTrophyId,
  ) async {
    if (namesByTrophyId.isEmpty) return;
    await _db.transaction(() async {
      for (final entry in namesByTrophyId.entries) {
        await (_db.update(_db.trophies)..where(
              (t) => t.gameSlug.equals(gameSlug) & t.id.equals(entry.key),
            ))
            .write(TrophiesCompanion(nameEn: Value(entry.value)));
      }
    });
  }

  List<LibraryGame> _mapRows(List<TypedResult> rows) {
    final builders = <String, _GameBuilder>{};
    for (final row in rows) {
      final game = row.readTable(_db.games);
      final builder = builders.putIfAbsent(game.slug, () => _GameBuilder(game));
      final group = row.readTableOrNull(_db.trophyGroups);
      if (group == null) continue;
      final groupBuilder = builder.groups.putIfAbsent(
        group.groupId,
        () => _GroupBuilder(group),
      );
      final trophy = row.readTableOrNull(_db.trophies);
      if (trophy != null) groupBuilder.trophies.add(trophy);
    }

    return builders.values.map((builder) => builder.build()).toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
  }
}

class _GameBuilder {
  _GameBuilder(this.row);

  final GameRow row;
  final Map<String, _GroupBuilder> groups = {};

  LibraryGame build() {
    final sortedGroups = groups.values.toList()
      ..sort((a, b) => a.row.position.compareTo(b.row.position));
    final earned = <String, DateTime>{};
    final detailGroups = <TrophyGroup>[];

    for (final group in sortedGroups) {
      final sortedTrophies = group.trophies.toList()
        ..sort((a, b) => a.position.compareTo(b.position));
      final trophies = <Trophy>[];
      for (final trophy in sortedTrophies) {
        if (trophy.earnedAt != null) earned[trophy.id] = trophy.earnedAt!;
        trophies.add(
          Trophy(
            id: trophy.id,
            name: trophy.name,
            nameEn: trophy.nameEn,
            description: trophy.description,
            type: _typeFromName(trophy.type),
            icon: trophy.icon,
            hidden: trophy.hidden,
            rarity: trophy.rarity,
          ),
        );
      }
      detailGroups.add(
        TrophyGroup(
          id: group.row.groupId,
          name: group.row.name,
          isDlc: group.row.isDlc,
          trophies: trophies,
        ),
      );
    }

    return LibraryGame(
      game: GameDetail(
        slug: row.slug,
        title: row.title,
        platform: row.platform,
        image: row.image,
        groups: detailGroups,
      ),
      earned: earned,
      addedAt: row.addedAt,
    );
  }
}

class _GroupBuilder {
  _GroupBuilder(this.row);

  final TrophyGroupRow row;
  final List<TrophyRow> trophies = [];
}

TrophyType _typeFromName(String value) {
  for (final type in TrophyType.values) {
    if (type.name == value) return type;
  }
  return TrophyType.bronze;
}
