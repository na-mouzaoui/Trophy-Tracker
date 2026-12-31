import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/guide.dart';
import '../../../core/domain/models.dart';
import '../../../core/network/powerpyx_client.dart';
import '../../../core/network/powerpyx_parsers.dart';
import '../../../core/network/psntl_client.dart';
import '../../library/application/library_providers.dart';
import '../../library/data/library_repository.dart';
import '../data/guide_repository.dart';

final guideServiceProvider = Provider<GuideService>(
  (ref) => GuideService(
    ref.watch(powerPyxClientProvider),
    GuideRepository(ref.watch(appDatabaseProvider)),
    ref.watch(psntlClientProvider),
    ref.watch(libraryRepositoryProvider),
  ),
);

/// Charge, met en cache et apparie le guide PowerPyx d'un jeu.
class GuideService {
  GuideService(this._client, this._guides, this._psntl, this._library);

  final PowerPyxClient _client;
  final GuideRepository _guides;
  final PsntlClient _psntl;
  final LibraryRepository _library;

  /// Cache de session (y compris les jeux sans guide).
  final Map<String, ParsedGuide?> _session = {};
  final Map<String, Future<ParsedGuide?>> _inflight = {};

  Future<MatchedGuide?> guideForGame(
    LibraryGame entry, {
    bool forceRefresh = false,
  }) async {
    final slug = entry.game.slug;

    if (forceRefresh) {
      _session.remove(slug);
      _inflight.remove(slug);
    }

    // Jeux importés avant l'ajout des noms anglais : on récupère les noms
    // d'origine pour pouvoir apparier les trophées au guide.
    final current = await _withEnglishNames(entry);

    if (!forceRefresh) {
      if (_session.containsKey(slug)) return _match(current, _session[slug]);
      final cached = await _guides.getCachedGuide(slug);
      if (cached != null) {
        _session[slug] = cached;
        return _match(current, cached);
      }
    }

    final pending = _inflight[slug];
    if (pending != null) return _match(current, await pending);

    final future = _load(current);
    _inflight[slug] = future;
    try {
      final guide = await future;
      _session[slug] = guide;
      return _match(current, guide);
    } finally {
      _inflight.remove(slug);
    }
  }

  Future<LibraryGame> _withEnglishNames(LibraryGame entry) async {
    if (!entry.game.allTrophies.any((trophy) => trophy.nameEn == null)) {
      return entry;
    }
    final english = await _psntl.fetchGame(entry.game.slug, lang: 'en');
    await _library.updateEnglishNames(entry.game.slug, {
      for (final trophy in english.allTrophies)
        trophy.id: trophy.nameEn ?? trophy.name,
    });
    return await _library.getGame(entry.game.slug) ?? entry;
  }

  Future<ParsedGuide?> _load(LibraryGame entry) async {
    final guide = await _client.findGuide(
      gameTitle: entry.game.title,
      platform: entry.game.platform,
      trophies: entry.game.allTrophies,
    );
    if (guide != null) {
      await _guides.saveGuide(entry.game.slug, guide);
    }
    return guide;
  }

  MatchedGuide? _match(LibraryGame entry, ParsedGuide? guide) {
    if (guide == null) return null;
    return MatchedGuide(
      guide: guide,
      byTrophyId: matchGuideEntries(guide.entries, entry.game.allTrophies),
    );
  }
}
