import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trophy_tracker/app/app.dart';
import 'package:trophy_tracker/core/domain/guide.dart';
import 'package:trophy_tracker/core/domain/models.dart';
import 'package:trophy_tracker/core/network/psntl_client.dart';
import 'package:trophy_tracker/features/guides/application/guide_service.dart';
import 'package:trophy_tracker/features/guides/application/translation_service.dart';
import 'package:trophy_tracker/features/library/application/library_providers.dart';
import 'package:trophy_tracker/features/library/data/library_repository.dart';
import 'package:trophy_tracker/features/settings/application/settings_providers.dart';
import 'package:trophy_tracker/features/settings/data/settings_repository.dart';

LibraryGame _demoEntry() {
  return LibraryGame(
    game: const GameDetail(
      slug: 'demo-ps5',
      title: 'Nebula Drift',
      platform: 'PS5',
      groups: [
        TrophyGroup(
          id: 'base',
          name: 'Jeu de base',
          isDlc: false,
          trophies: [
            Trophy(
              id: '1',
              name: 'Premier pas',
              description: 'Terminer le tutoriel.',
              type: TrophyType.bronze,
              rarity: 70,
            ),
            Trophy(
              id: '2',
              name: 'Trophée caché',
              description: 'Secret.',
              type: TrophyType.silver,
              hidden: true,
              rarity: 12.5,
            ),
          ],
        ),
      ],
    ),
    earned: const {},
    addedAt: DateTime(2026),
  );
}

LibraryGame _dlcEntry() {
  return LibraryGame(
    game: const GameDetail(
      slug: 'dlc-demo-ps5',
      title: 'Nebula Drift',
      platform: 'PS5',
      groups: [
        TrophyGroup(
          id: 'base',
          name: 'Jeu de base',
          isDlc: false,
          trophies: [
            Trophy(
              id: '1',
              name: 'Trophée de base',
              description: 'Base.',
              type: TrophyType.bronze,
            ),
          ],
        ),
        TrophyGroup(
          id: 'dlc-1',
          name: 'Extension Stellaire',
          isDlc: true,
          trophies: [
            Trophy(
              id: '2',
              name: 'Trophée du DLC',
              description: 'DLC.',
              type: TrophyType.silver,
            ),
          ],
        ),
      ],
    ),
    earned: const {},
    addedAt: DateTime(2026),
  );
}

LibraryGame _completeEntry() {
  return LibraryGame(
    game: const GameDetail(
      slug: 'done-ps4',
      title: 'Echoes of Kael',
      platform: 'PS4',
      groups: [
        TrophyGroup(
          id: 'base',
          name: 'Jeu de base',
          isDlc: false,
          trophies: [
            Trophy(
              id: '1',
              name: 'Platine',
              description: 'Tout terminer.',
              type: TrophyType.platinum,
              rarity: 4.2,
            ),
          ],
        ),
      ],
    ),
    earned: {'1': DateTime(2026, 12, 30)},
    addedAt: DateTime(2026, 12, 29),
  );
}

class _FakeRepository implements LibraryRepository {
  _FakeRepository([List<LibraryGame> initial = const []]) : _games = initial;

  List<LibraryGame> _games;
  final _controller = StreamController<List<LibraryGame>>.broadcast();

  @override
  Stream<List<LibraryGame>> watchLibrary() async* {
    yield _games;
    yield* _controller.stream;
  }

  @override
  Stream<LibraryGame?> watchGame(String slug) {
    return watchLibrary().map((library) {
      for (final entry in library) {
        if (entry.game.slug == slug) return entry;
      }
      return null;
    });
  }

  @override
  Future<bool> hasGame(String slug) async =>
      _games.any((entry) => entry.game.slug == slug);

  @override
  Future<void> importGame(GameDetail detail) async {
    if (_games.any((entry) => entry.game.slug == detail.slug)) return;
    _games = [
      ..._games,
      LibraryGame(
        game: detail,
        earned: const {},
        addedAt: DateTime(2026, 12, 31),
      ),
    ];
    _controller.add(_games);
  }

  @override
  Future<void> toggleTrophy(String gameSlug, String trophyId) async {
    LibraryGame toggle(LibraryGame entry) {
      final earned = Map<String, DateTime>.from(entry.earned);
      if (earned.containsKey(trophyId)) {
        earned.remove(trophyId);
      } else {
        earned[trophyId] = DateTime(2026, 12, 30);
      }
      return LibraryGame(
        game: entry.game,
        addedAt: entry.addedAt,
        earned: earned,
      );
    }

    _games = [
      for (final entry in _games)
        if (entry.game.slug == gameSlug) toggle(entry) else entry,
    ];
    _controller.add(_games);
  }

  @override
  Future<void> setGroupEarned(
    String gameSlug,
    String groupId,
    bool earned,
  ) async {}

  @override
  Future<void> removeGame(String slug) async {
    _games = _games.where((entry) => entry.game.slug != slug).toList();
    _controller.add(_games);
  }

  @override
  Future<LibraryGame?> getGame(String slug) async {
    for (final entry in _games) {
      if (entry.game.slug == slug) return entry;
    }
    return null;
  }

  @override
  Future<bool> hasMissingEnglishNames(String slug) async => false;

  @override
  Future<void> updateEnglishNames(
    String gameSlug,
    Map<String, String> namesByTrophyId,
  ) async {}
}

class _FakeGuideService implements GuideService {
  _FakeGuideService(this.guide);

  final MatchedGuide? guide;

  @override
  Future<MatchedGuide?> guideForGame(
    LibraryGame entry, {
    bool forceRefresh = false,
  }) async => guide;
}

class _FakeTranslationService implements TranslationService {
  _FakeTranslationService({this.fail = false});

  final bool fail;

  @override
  Future<String> translate({
    required String cacheKey,
    required String source,
  }) async {
    if (fail) throw const TranslationException('échec');
    return 'Traduction française de la solution.';
  }
}

class _FakePsntlClient extends PsntlClient {
  _FakePsntlClient(this.detail);

  final GameDetail detail;

  @override
  Future<List<GameSearchResult>> search(String query) async => [
    GameSearchResult(
      slug: detail.slug,
      title: detail.title,
      platform: detail.platform,
      trophyCount: detail.totalTrophies,
    ),
  ];

  @override
  Future<GameDetail> fetchGame(String slug, {String lang = 'fr'}) async =>
      detail;
}

class _FakeSettingsRepository implements SettingsRepository {
  final Map<String, String> values = {};

  @override
  Future<String?> get(String key) async => values[key];

  @override
  Future<void> set(String key, String value) async {
    values[key] = value;
  }
}

Future<void> _pumpApp(
  WidgetTester tester,
  _FakeRepository repository, {
  TranslationService? translationService,
  SettingsRepository? settingsRepository,
  List<Override> extraOverrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        libraryRepositoryProvider.overrideWithValue(repository),
        settingsRepositoryProvider.overrideWithValue(
          settingsRepository ?? _FakeSettingsRepository(),
        ),
        translationServiceProvider.overrideWithValue(
          translationService ?? _FakeTranslationService(),
        ),
        ...extraOverrides,
      ],
      child: const TrophyTrackerApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bibliothèque vide : tableau de bord avec tirets et onglets', (
    tester,
  ) async {
    await _pumpApp(tester, _FakeRepository());

    expect(find.text('Ma bibliothèque'), findsOneWidget);
    expect(find.text('— pts'), findsOneWidget);
    expect(find.text('— / —'), findsNWidgets(4));
    expect(find.text('Aucun jeu'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Démo'), findsNothing);
  });

  testWidgets('l’onglet Recherche affiche le champ de recherche', (
    tester,
  ) async {
    await _pumpApp(tester, _FakeRepository());

    await tester.tap(find.byIcon(Icons.search_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Recherche'), findsWidgets);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets(
    'ouvrir un jeu permet de cocher un trophée et de révéler un secret',
    (tester) async {
      await _pumpApp(tester, _FakeRepository([_demoEntry()]));

      expect(find.text('Nebula Drift'), findsOneWidget);
      expect(find.text('0 / 2 trophées'), findsWidgets);

      await tester.tap(find.text('Nebula Drift'));
      await tester.pumpAndSettle();

      expect(find.text('Premier pas'), findsOneWidget);
      expect(find.text('Trophée secret'), findsOneWidget);
      expect(find.text('Révéler'), findsOneWidget);

      await tester.tap(find.text('Révéler'));
      await tester.pumpAndSettle();
      expect(find.text('Trophée caché'), findsOneWidget);
      expect(find.text('Révéler'), findsNothing);

      await tester.tap(find.text('Premier pas'));
      await tester.pumpAndSettle();

      expect(find.text('1 / 2 trophées'), findsWidgets);
      // 15 points de bronze sur 45 points (bronze + argent) = 33 %.
      expect(find.text('33 %'), findsWidgets);
      expect(find.textContaining('Obtenu le'), findsOneWidget);
    },
  );

  testWidgets(
    'les trophées du jeu de base et des DLC sont séparés et pliables',
    (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _pumpApp(tester, _FakeRepository([_dlcEntry()]));
      await tester.tap(find.text('Nebula Drift'));
      await tester.pumpAndSettle();

      expect(find.text('Jeu de base'), findsOneWidget);
      expect(find.text('Extension Stellaire'), findsOneWidget);
      expect(find.text('Trophée de base'), findsOneWidget);
      // Le DLC est replié par défaut.
      expect(find.text('Trophée du DLC'), findsNothing);
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsOneWidget);

      await tester.tap(find.text('Extension Stellaire'));
      await tester.pumpAndSettle();
      expect(find.text('Trophée du DLC'), findsOneWidget);

      await tester.tap(find.text('Jeu de base'));
      await tester.pumpAndSettle();
      expect(find.text('Trophée de base'), findsNothing);
      expect(find.text('Trophée du DLC'), findsOneWidget);
    },
  );

  testWidgets('filtres de la bibliothèque : Terminés, Platines, À compléter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpApp(tester, _FakeRepository([_demoEntry(), _completeEntry()]));

    expect(find.text('Nebula Drift'), findsOneWidget);
    expect(find.text('Echoes of Kael'), findsOneWidget);

    await tester.tap(find.text('Terminés'));
    await tester.pumpAndSettle();
    expect(find.text('Nebula Drift'), findsNothing);
    expect(find.text('Echoes of Kael'), findsOneWidget);

    await tester.tap(find.text('Platines'));
    await tester.pumpAndSettle();
    expect(find.text('Nebula Drift'), findsNothing);
    expect(find.text('Echoes of Kael'), findsOneWidget);

    await tester.tap(find.text('À compléter'));
    await tester.pumpAndSettle();
    expect(find.text('Nebula Drift'), findsOneWidget);
    expect(find.text('Echoes of Kael'), findsNothing);

    await tester.tap(find.text('Tous'));
    await tester.pumpAndSettle();
    expect(find.text('Nebula Drift'), findsOneWidget);
    expect(find.text('Echoes of Kael'), findsOneWidget);
  });

  testWidgets('l’onglet Statistiques affiche le palmarès', (tester) async {
    await _pumpApp(tester, _FakeRepository([_demoEntry(), _completeEntry()]));

    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Statistiques'), findsWidgets);
    expect(find.text('JEUX SUIVIS'), findsOneWidget);
    expect(find.text('1 / 3 trophées'), findsOneWidget);
    expect(find.text('300 pts'), findsWidgets);
    expect(find.text('PLATINES'), findsOneWidget);
  });

  testWidgets('retirer un jeu depuis sa page avec confirmation', (
    tester,
  ) async {
    await _pumpApp(tester, _FakeRepository([_demoEntry()]));

    await tester.tap(find.text('Nebula Drift'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Retirer ce jeu ?'), findsOneWidget);

    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();

    expect(find.text('Ma bibliothèque'), findsOneWidget);
    expect(find.text('Nebula Drift'), findsNothing);
    expect(find.text('Aucun jeu'), findsOneWidget);
  });

  MatchedGuide demoGuide({
    GuideSource source = GuideSource.powerPyx,
    String solution = 'Solution de test pour le premier trophée.',
  }) {
    final entry = GuideEntry(
      name: 'Premier pas',
      description: '',
      type: 'bronze',
      solution: solution,
      videoIds: const [],
    );
    return MatchedGuide(
      guide: ParsedGuide(
        source: source,
        slug: 'demo',
        title: 'Guide de démo',
        url: source == GuideSource.psthc
            ? 'https://www.psthc.fr/games/demo/guide'
            : 'https://www.powerpyx.com/demo/',
        entries: [entry],
      ),
      byTrophyId: {'1': entry},
    );
  }

  testWidgets('déplier un trophée affiche sa solution traduite en français', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _FakeRepository([_demoEntry()]),
      extraOverrides: [
        guideServiceProvider.overrideWithValue(_FakeGuideService(demoGuide())),
      ],
    );

    await tester.tap(find.text('Nebula Drift'));
    await tester.pumpAndSettle();

    expect(find.text('Traduction française de la solution.'), findsNothing);
    // Un seul trophée dépliable : le trophée secret masqué n'a pas de bouton.
    expect(find.byIcon(Icons.expand_more_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.expand_more_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Traduction française de la solution.'), findsOneWidget);
    expect(
      find.text('Solution de test pour le premier trophée.'),
      findsNothing,
    );
    expect(find.text('Guide complet'), findsOneWidget);
    expect(find.text('Chercher sur YouTube'), findsOneWidget);
  });

  testWidgets('si la traduction échoue, la solution source reste lisible', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _FakeRepository([_demoEntry()]),
      translationService: _FakeTranslationService(fail: true),
      extraOverrides: [
        guideServiceProvider.overrideWithValue(_FakeGuideService(demoGuide())),
      ],
    );

    await tester.tap(find.text('Nebula Drift'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.expand_more_rounded));
    await tester.pumpAndSettle();

    expect(
      find.text('Solution de test pour le premier trophée.'),
      findsOneWidget,
    );
    expect(find.text('Réessayer la traduction'), findsOneWidget);
  });

  testWidgets('une solution PSTHC française s’affiche sans traduction', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _FakeRepository([_demoEntry()]),
      translationService: _FakeTranslationService(fail: true),
      extraOverrides: [
        guideServiceProvider.overrideWithValue(
          _FakeGuideService(
            demoGuide(
              source: GuideSource.psthc,
              solution: 'Solution française de PSTHC.',
            ),
          ),
        ),
      ],
    );

    await tester.tap(find.text('Nebula Drift'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.expand_more_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Solution française de PSTHC.'), findsOneWidget);
    expect(find.text('Réessayer la traduction'), findsNothing);
  });

  testWidgets('consulter un jeu ne l’ajoute pas ; le bouton Ajouter l’ajoute', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeRepository();
    final detail = _demoEntry().game;
    await _pumpApp(
      tester,
      repository,
      extraOverrides: [
        psntlClientProvider.overrideWithValue(_FakePsntlClient(detail)),
      ],
    );

    await tester.tap(find.byIcon(Icons.search_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'nebula');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Nebula Drift'), findsOneWidget);
    expect(find.text('Ajouter'), findsOneWidget);

    await tester.tap(find.text('Nebula Drift'));
    await tester.pumpAndSettle();

    expect(find.text('Ajouter à la bibliothèque'), findsOneWidget);
    expect(find.text('Tout cocher'), findsNothing);
    expect(await repository.hasGame('demo-ps5'), isFalse);

    await tester.tap(find.text('Ajouter à la bibliothèque'));
    await tester.pumpAndSettle();

    expect(await repository.hasGame('demo-ps5'), isTrue);
    expect(find.text('Ajouter à la bibliothèque'), findsNothing);
    expect(find.text('Tout cocher'), findsOneWidget);
    expect(find.byTooltip('Retirer ce jeu'), findsOneWidget);
  });

  testWidgets('les paramètres permettent de choisir la source PSTHC', (
    tester,
  ) async {
    final settings = _FakeSettingsRepository();
    await _pumpApp(tester, _FakeRepository(), settingsRepository: settings);

    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('PowerPyx'), findsOneWidget);
    expect(find.text('PSTHC'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);

    await tester.tap(find.text('PSTHC'));
    await tester.pumpAndSettle();

    expect(settings.values['guide_source'], 'psthc');
  });
}
