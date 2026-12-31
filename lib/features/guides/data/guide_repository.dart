import 'dart:convert';

import '../../../core/domain/guide.dart';
import '../../library/data/app_database.dart';

/// Cache local des guides analysés (7 jours), pour un accès hors ligne.
class GuideRepository {
  GuideRepository(this._db);

  final AppDatabase _db;

  static const _ttl = Duration(days: 7);

  Future<ParsedGuide?> getCachedGuide(String gameSlug) async {
    final row = await (_db.select(
      _db.guideCache,
    )..where((t) => t.gameSlug.equals(gameSlug))).getSingleOrNull();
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

  Future<void> saveGuide(String gameSlug, ParsedGuide guide) async {
    await _db
        .into(_db.guideCache)
        .insertOnConflictUpdate(
          GuideCacheCompanion.insert(
            gameSlug: gameSlug,
            payload: jsonEncode(guide.toJson()),
            fetchedAt: DateTime.now(),
          ),
        );
  }
}
