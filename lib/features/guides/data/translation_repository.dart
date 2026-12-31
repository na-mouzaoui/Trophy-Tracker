import '../../library/data/app_database.dart';

/// Cache local des solutions traduites en français.
class TranslationRepository {
  TranslationRepository(this._db);

  final AppDatabase _db;

  Future<String?> get(String cacheKey) async {
    final row = await (_db.select(
      _db.translations,
    )..where((t) => t.cacheKey.equals(cacheKey))).getSingleOrNull();
    return row?.translatedText;
  }

  Future<void> save(String cacheKey, String text) async {
    await _db
        .into(_db.translations)
        .insertOnConflictUpdate(
          TranslationsCompanion.insert(
            cacheKey: cacheKey,
            translatedText: text,
            fetchedAt: DateTime.now(),
          ),
        );
  }
}
