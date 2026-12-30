import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trophy_tracker/app/app.dart';
import 'package:trophy_tracker/core/domain/models.dart';
import 'package:trophy_tracker/features/library/application/library_providers.dart';
import 'package:trophy_tracker/features/library/data/library_repository.dart';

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
  Future<void> importGame(GameDetail detail) async {}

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
  Future<void> removeGame(String slug) async {}
}

Future<void> _pumpApp(WidgetTester tester, _FakeRepository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [libraryRepositoryProvider.overrideWithValue(repository)],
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
      expect(find.text('50 %'), findsWidgets);
      expect(find.textContaining('Obtenu le'), findsOneWidget);
    },
  );
}
