import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/guide.dart';
import '../../../core/domain/models.dart';
import '../../../core/network/powerpyx_client.dart';
import '../../../core/network/powerpyx_parsers.dart';
import '../../../core/network/psntl_client.dart';
import '../../../core/network/psthc_client.dart';
import '../../library/application/library_providers.dart';
import '../../library/data/library_repository.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../data/guide_repository.dart';

final guideServiceProvider = Provider<GuideService>(
  (ref) => GuideService(
    ref.watch(powerPyxClientProvider),
    ref.watch(psthcClientProvider),
    GuideRepository(ref.watch(appDatabaseProvider)),
    ref.watch(psntlClientProvider),
    ref.watch(libraryRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
  ),
);

/// Charge, met en cache et apparie le guide du jeu selon la source choisie.
class GuideService {
  GuideService(
    this._powerPyx,
    this._psthc,
    this._guides,
    this._psntl,
    this._library,
    this._settings,
  );

  final PowerPyxClient _powerPyx;
  final PsthcClient _psthc;
  final GuideRepository _guides;
  final PsntlClient _psntl;
  final LibraryRepository _library;
  final SettingsRepository _settings;

  /// Cache de session par source et par jeu (y compris les jeux sans guide).
  final Map<String, ParsedGuide?> _session = {};
  final Map<String, Future<ParsedGuide?>> _inflight = {};

  Future<GuideSource> _selectedSource() async {
    final stored = await _settings.get(guideSourceKey);
    return GuideSource.values.firstWhere(
      (source) => source.name == stored,
      orElse: () => GuideSource.powerPyx,
    );
  }

  Future<MatchedGuide?> guideForGame(
    LibraryGame entry, {
    bool forceRefresh = false,
  }) async {
    final slug = entry.game.slug;
    final source = await _selectedSource();
    final key = '${source.name}|$slug';

    if (forceRefresh) {
      _session.remove(key);
      _inflight.remove(key);
    }

    // PowerPyx est en anglais : on récupère les noms d'origine pour apparier
    // les trophées. PSTHC est en français et s'apparie aux noms français.
    final current = source == GuideSource.powerPyx
        ? await _withEnglishNames(entry)
        : entry;

    if (!forceRefresh) {
      if (_session.containsKey(key)) return _match(current, _session[key]);
      final cached = await _guides.getCachedGuide(slug, source);
      if (cached != null) {
        _session[key] = cached;
        return _match(current, cached);
      }
    }

    final pending = _inflight[key];
    if (pending != null) return _match(current, await pending);

    final future = _load(current, source);
    _inflight[key] = future;
    try {
      final guide = await future;
      _session[key] = guide;
      return _match(current, guide);
    } finally {
      _inflight.remove(key);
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

  Future<ParsedGuide?> _load(LibraryGame entry, GuideSource source) async {
    final guide = switch (source) {
      GuideSource.powerPyx => await _powerPyx.findGuide(
        gameTitle: entry.game.title,
        platform: entry.game.platform,
        trophies: entry.game.allTrophies,
      ),
      GuideSource.psthc => await _psthc.findGuide(
        gameTitle: entry.game.title,
        platform: entry.game.platform,
        trophies: entry.game.allTrophies,
      ),
    };
    if (guide != null) {
      await _guides.saveGuide(entry.game.slug, source, guide);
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
