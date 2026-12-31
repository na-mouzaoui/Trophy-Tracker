import 'dart:convert';

import '../../../core/domain/guide.dart';
import '../../library/data/app_database.dart';

/// Cache local des guides analysés (7 jours), pour un accès hors ligne.
class GuideRepository {
  GuideRepository(this._db);

  final AppDatabase _db;

  static const _ttl = Duration(days: 7);

  String _cacheKey(String gameSlug, GuideSource source) =>
      '$gameSlug::${source.name}';

  Future<ParsedGuide?> getCachedGuide(
    String gameSlug,
    GuideSource source,
  ) async {
    final row =
        await (_db.select(_db.guideCache)
              ..where((t) => t.gameSlug.equals(_cacheKey(gameSlug, source))))
            .getSingleOrNull();
    if (row == null) return null;
    if (DateTime.now().difference(row.fetchedAt) > _ttl) return null;
    try {
      final decoded = jsonDecode(row.payload);
      if (decoded is Map) {
        return ParsedGuide.fromJson(decoded.cast<String, dynamic>());
      }
    } catch (_) {
      // Cache illisible : on ignore et on refera la requête.
    }
    return null;
  }

  Future<void> saveGuide(
    String gameSlug,
    GuideSource source,
    ParsedGuide guide,
  ) async {
    await _db
        .into(_db.guideCache)
        .insertOnConflictUpdate(
          GuideCacheCompanion.insert(
            gameSlug: _cacheKey(gameSlug, source),
            payload: jsonEncode(guide.toJson()),
            fetchedAt: DateTime.now(),
          ),
        );
  }
}
